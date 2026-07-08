import Foundation

// MARK: - Classification Result
struct ClassificationResult: Sendable {
    let language: String
    let errorType: String
    let explanation: String
    let matchedErrorId: String?

    /// Looks up the matched error in the app's predefined error library.
    var matchedErrorItem: ErrorItem? {
        guard let id = matchedErrorId else { return nil }
        return ErrorData.allErrors.first { $0.id == id }
    }
}

// MARK: - Classification Errors
enum ClassificationError: LocalizedError {
    case missingAPIKey
    case networkError(String)
    case invalidResponse
    case apiError(String)

    var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            return "Claude API key not configured."
        case .networkError(let msg):
            return "Network error: \(msg)"
        case .invalidResponse:
            return "Received an invalid response from the AI."
        case .apiError(let msg):
            return "API error: \(msg)"
        }
    }
}

// MARK: - Error Classifier (Claude API + Enhanced Local Fallback)
/// Classifies error text using the Anthropic Claude API.
/// Falls back to a comprehensive local pattern matching if the API call fails.
actor ErrorClassifier {

    /// All valid error IDs the app supports, used in the Claude prompt
    /// so the AI returns a matchable ID.
    private static let validErrorIds: [String: String] = [
        "syntax-error": "Syntax Error",
        "type-mismatch": "Type Error / Type Mismatch",
        "undeclared-variable": "Undeclared Variable / Cannot Find in Scope",
        "redeclaration-variable": "Redeclaration / Invalid Redeclaration",
        "invalid-function-call": "Invalid Function Call / Missing/Extra Arguments",
        "null-pointer": "Null Pointer / Force Unwrap Nil",
        "arithmetic-exception": "Arithmetic Exception / Division by Zero",
        "index out of bounds": "Index Out of Bounds / Array Index Out of Range",
        "Infinite loop": "Infinite Loop / Execution Timeout",
        "Stack overflow": "Stack Overflow / Too Much Recursion",
        "memory-leak": "Memory Leak / Out of Memory",
        "thread-deadlock": "Thread Deadlock / Race Condition"
    ]

    /// Classifies the extracted text using Claude API, with local fallback.
    /// - Parameter text: The OCR-extracted text from the user's photo.
    /// - Returns: A `ClassificationResult` with error type, explanation, and matched ID.
    func classifyError(from text: String) async throws -> ClassificationResult {
        // Try Claude API first
        do {
            return try await callClaudeAPI(text: text)
        } catch {
            // Fallback to local pattern matching if API fails
            print("⚠️ Claude API failed: \(error.localizedDescription). Using local fallback.")
            return localPatternMatch(text: text)
        }
    }

    // MARK: - Claude API Call

    private func callClaudeAPI(text: String) async throws -> ClassificationResult {
        let apiKey = Secrets.claudeAPIKey
        guard apiKey != "YOUR_CLAUDE_API_KEY_HERE" && !apiKey.isEmpty else {
            throw ClassificationError.missingAPIKey
        }

        let url = URL(string: "https://api.anthropic.com/v1/messages")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.addValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        request.addValue("application/json", forHTTPHeaderField: "content-type")

        let errorIdList = Self.validErrorIds.map { "  - \"\($0.key)\" → \($0.value)" }.joined(separator: "\n")

        let systemPrompt = """
        You are an expert programming error classifier. The user will provide text extracted from a screenshot of a code error or buggy code.

        Your job:
        1. Identify the programming language.
        2. Classify the error type. You MUST try to match it to one of these predefined error IDs:
        \(errorIdList)
        3. Give a short, beginner-friendly explanation of why this error happens (2-3 sentences max).

        Return ONLY valid JSON (no markdown fences, no extra text) in this exact format:
        {
          "language": "Swift",
          "errorType": "Syntax Error",
          "explanation": "Your code has a missing closing parenthesis...",
          "matchedErrorId": "syntax-error"
        }

        If the error doesn't match any predefined ID, set "matchedErrorId" to null.
        If you cannot determine the language, set "language" to "Unknown".
        """

        let body: [String: Any] = [
            "model": "claude-sonnet-4-20250514",
            "max_tokens": 300,
            "system": systemPrompt,
            "messages": [
                ["role": "user", "content": "Here is the text extracted from a screenshot of a coding error:\n\n\(text)"]
            ]
        ]

        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw ClassificationError.invalidResponse
        }

        guard httpResponse.statusCode == 200 else {
            let errorBody = String(data: data, encoding: .utf8) ?? "Unknown error"
            throw ClassificationError.apiError("HTTP \(httpResponse.statusCode): \(errorBody)")
        }

        return try parseClaudeResponse(data: data)
    }

    // MARK: - Response Parsing

    private func parseClaudeResponse(data: Data) throws -> ClassificationResult {
        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let content = json["content"] as? [[String: Any]],
              let firstBlock = content.first,
              let textResponse = firstBlock["text"] as? String else {
            throw ClassificationError.invalidResponse
        }

        // Strip markdown code fences if present (```json ... ```)
        let cleaned = stripCodeFences(textResponse)

        guard let responseData = cleaned.data(using: .utf8),
              let parsed = try JSONSerialization.jsonObject(with: responseData) as? [String: Any] else {
            throw ClassificationError.invalidResponse
        }

        let language = parsed["language"] as? String ?? "Unknown"
        let errorType = parsed["errorType"] as? String ?? "Unknown Error"
        let explanation = parsed["explanation"] as? String ?? "Could not determine the error cause."
        let matchedId = parsed["matchedErrorId"] as? String

        return ClassificationResult(
            language: language,
            errorType: errorType,
            explanation: explanation,
            matchedErrorId: matchedId
        )
    }

    /// Strips markdown code fences (```json ... ```) that Claude sometimes adds.
    private func stripCodeFences(_ text: String) -> String {
        var result = text.trimmingCharacters(in: .whitespacesAndNewlines)
        // Remove opening fence
        if result.hasPrefix("```") {
            if let newlineIndex = result.firstIndex(of: "\n") {
                result = String(result[result.index(after: newlineIndex)...])
            }
        }
        // Remove closing fence
        if result.hasSuffix("```") {
            result = String(result.dropLast(3))
        }
        return result.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    // MARK: - Enhanced Local Pattern Matching

    /// A single pattern rule with weighted phrases for scoring.
    private struct PatternRule {
        let errorType: String
        let id: String
        let language: String?
        let explanation: String
        /// (phrase, weight) — higher weight = stronger signal for this error type
        let phrases: [(String, Int)]
    }

    /// Comprehensive local classifier used when the Claude API is unreachable.
    /// Covers all error IDs in the app with extensive phrase lists for
    /// real-world error messages across Swift, Python, Java, JavaScript, C/C++, Kotlin, Rust, Go, etc.
    private func localPatternMatch(text: String) -> ClassificationResult {
        let lowText = text.lowercased()

        let rules: [PatternRule] = [

            // ─── Syntax Error ───────────────────────────────────────
            PatternRule(
                errorType: "Syntax Error",
                id: "syntax-error",
                language: nil,
                explanation: "Your code has a grammar mistake — a missing bracket, semicolon, or mistyped keyword that prevents it from compiling.",
                phrases: [
                    // Generic / multi-language
                    ("syntax error", 20),
                    ("syntaxerror", 20),
                    ("unexpected token", 18),
                    ("parse error", 18),
                    ("parsing error", 16),
                    ("invalid syntax", 18),
                    ("expected expression", 16),
                    ("expected declaration", 16),
                    ("expected identifier", 14),
                    ("unexpected end of input", 16),
                    ("unexpected end of file", 16),
                    ("unexpected eof", 14),
                    // Punctuation-related
                    ("expected ';'", 16),
                    ("expected ')'", 16),
                    ("expected '}'", 16),
                    ("expected ':'", 14),
                    ("expected ','", 14),
                    ("missing semicolon", 16),
                    ("missing closing", 14),
                    ("missing opening", 14),
                    ("unterminated string", 16),
                    ("unterminated comment", 14),
                    ("unbalanced", 10),
                    // Swift
                    ("expected pattern", 14),
                    ("consecutive statements", 14),
                    ("closure expression", 10),
                    // Python
                    ("indentationerror", 18),
                    ("unexpected indent", 16),
                    ("unexpected unindent", 16),
                    ("tabulation error", 12),
                    ("taberror", 14),
                    ("eol while scanning", 14),
                    // Java / C / C++
                    ("';' expected", 16),
                    ("')' expected", 16),
                    ("illegal start of expression", 14),
                    ("illegal start of type", 14),
                    ("reached end of file while parsing", 14),
                    // JavaScript / TypeScript
                    ("unexpected string", 12),
                    ("unexpected number", 12),
                    ("missing ) after argument list", 14),
                    ("missing } ", 10),
                    // Rust
                    ("expected one of", 12),
                    ("unexpected closing delimiter", 14),
                    // Go
                    ("expected operand", 12),
                    ("expected ',' or ')'", 12),
                ]
            ),

            // ─── Type Error / Type Mismatch ─────────────────────────
            PatternRule(
                errorType: "Type Error",
                id: "type-mismatch",
                language: nil,
                explanation: "You're trying to use a value of one type where a different type is expected — for example, passing a String where an Int is needed.",
                phrases: [
                    ("type mismatch", 20),
                    ("typeerror", 20),
                    ("type error", 20),
                    ("cannot convert value of type", 22),
                    ("cannot assign value of type", 22),
                    ("cannot convert", 14),
                    ("incompatible types", 18),
                    ("mismatched types", 18),
                    ("expected type", 12),
                    ("type 'string' is not assignable to type", 18),
                    ("no implicit conversion", 16),
                    ("inconvertible types", 14),
                    ("incompatible type", 14),
                    ("binary operator", 10),
                    ("cannot be applied to operands of type", 16),
                    ("operand type", 10),
                    // Swift
                    ("cannot convert return expression of type", 18),
                    ("binary operator '==' cannot be applied", 14),
                    ("argument type", 10),
                    ("value of type", 12),
                    // Python
                    ("unsupported operand type", 16),
                    ("can't multiply sequence", 12),
                    ("must be str, not int", 14),
                    ("not supported between instances of", 14),
                    ("expected str instance", 12),
                    // Java
                    ("loss of precision", 12),
                    ("possible lossy conversion", 14),
                    ("required:", 6),
                    // Rust
                    ("expected struct", 10),
                    ("mismatched types", 18),
                    // TypeScript
                    ("is not assignable to type", 18),
                    ("type 'number' is not assignable", 16),
                    ("argument of type", 10),
                ]
            ),

            // ─── Undeclared Variable / Cannot Find in Scope ─────────
            PatternRule(
                errorType: "Undeclared Variable",
                id: "undeclared-variable",
                language: nil,
                explanation: "You're using a variable or function name that hasn't been defined. Check for typos or make sure it's declared before use.",
                phrases: [
                    ("cannot find in scope", 22),
                    ("use of unresolved identifier", 22),
                    ("undeclared identifier", 20),
                    ("is not defined", 18),
                    ("nameerror", 20),
                    ("referenceerror", 20),
                    ("name error", 16),
                    ("reference error", 16),
                    ("undefined variable", 18),
                    ("not defined", 14),
                    ("was not declared", 14),
                    ("undeclared", 14),
                    ("not found in scope", 16),
                    // Swift
                    ("cannot find", 10),
                    ("use of undeclared", 16),
                    // Python
                    ("name '", 8),
                    ("is not defined", 18),
                    ("global name", 10),
                    // Java
                    ("cannot find symbol", 20),
                    ("cannot resolve symbol", 18),
                    ("symbol not found", 16),
                    // JavaScript
                    ("is not defined", 18),
                    ("is not a function", 14),
                    // C / C++
                    ("use of undeclared identifier", 20),
                    ("undeclared", 14),
                    ("was not declared in this scope", 20),
                    // Kotlin
                    ("unresolved reference", 18),
                    // Rust
                    ("cannot find value", 16),
                    ("not found in this scope", 18),
                    // Go
                    ("undefined:", 14),
                ]
            ),

            // ─── Redeclaration ──────────────────────────────────────
            PatternRule(
                errorType: "Redeclaration",
                id: "redeclaration-variable",
                language: nil,
                explanation: "You've declared the same variable or function name twice in the same scope. Rename one or remove the duplicate.",
                phrases: [
                    ("invalid redeclaration", 22),
                    ("redefinition of", 20),
                    ("already declared", 18),
                    ("duplicate definition", 18),
                    ("multiple definition of", 18),
                    ("redeclaration", 16),
                    ("previously declared", 14),
                    ("conflicting declaration", 16),
                    ("already been declared", 16),
                    // Swift
                    ("invalid redeclaration of", 22),
                    ("definition conflicts with", 14),
                    // JavaScript
                    ("has already been declared", 18),
                    ("identifier has already been declared", 20),
                    ("duplicate", 6),
                    // Java
                    ("variable is already defined", 18),
                    ("is already defined in", 16),
                    // Python
                    ("redefinition", 12),
                    // C / C++
                    ("redefinition of", 18),
                    ("previous definition", 12),
                    ("conflicting types", 14),
                ]
            ),

            // ─── Invalid Function Call ──────────────────────────────
            PatternRule(
                errorType: "Invalid Function Call",
                id: "invalid-function-call",
                language: nil,
                explanation: "You're calling a function with the wrong number of arguments, wrong argument types, or missing required parameters.",
                phrases: [
                    ("missing argument", 20),
                    ("extra argument", 20),
                    ("too many arguments", 18),
                    ("too few arguments", 18),
                    ("no exact matches in call", 20),
                    ("incorrect argument label", 18),
                    ("extraneous argument", 16),
                    ("missing required argument", 18),
                    ("argument count mismatch", 16),
                    ("takes 0 positional arguments but", 16),
                    ("takes 1 positional argument but", 16),
                    ("takes no arguments", 16),
                    // Swift
                    ("missing argument for parameter", 20),
                    ("extra argument in call", 20),
                    ("cannot invoke", 12),
                    ("argument passed to call that takes no arguments", 18),
                    // Python
                    ("positional arguments but", 14),
                    ("got an unexpected keyword argument", 16),
                    ("required positional argument", 16),
                    ("missing 1 required positional argument", 18),
                    ("missing required positional", 16),
                    // Java
                    ("method does not take", 14),
                    ("cannot be applied to given types", 16),
                    ("actual and formal argument lists differ in length", 18),
                    // JavaScript
                    ("is not a function", 12),
                    ("expected 0 arguments, but got", 14),
                    ("expected 1 argument, but got", 14),
                ]
            ),

            // ─── Null Pointer / Force Unwrap ────────────────────────
            PatternRule(
                errorType: "Null Pointer",
                id: "null-pointer",
                language: nil,
                explanation: "You're trying to use a value that is nil/null/None. Always check if a value exists before accessing it.",
                phrases: [
                    ("unexpectedly found nil", 24),
                    ("nullpointerexception", 24),
                    ("null pointer", 20),
                    ("force unwrap", 18),
                    ("fatal error: unexpectedly found nil", 24),
                    ("nil while unwrapping", 20),
                    ("cannot read properties of null", 18),
                    ("cannot read properties of undefined", 18),
                    ("nonetype", 16),
                    ("null reference", 16),
                    ("none type", 14),
                    ("attributeerror: 'nonetype'", 18),
                    ("nil value", 14),
                    ("null value", 14),
                    // Swift
                    ("optional value", 10),
                    ("unexpectedly found nil while unwrapping", 24),
                    ("unexpectedly found nil while implicitly unwrapping", 24),
                    ("thread 1: fatal error", 10),
                    // Java / Kotlin
                    ("java.lang.nullpointerexception", 24),
                    ("kotlin.kotlinnullpointerexception", 22),
                    // Python
                    ("attributeerror", 8),
                    ("has no attribute", 10),
                    ("nonetype object", 16),
                    ("'nonetype' object has no attribute", 18),
                    // JavaScript
                    ("typeerror: cannot read", 14),
                    ("of undefined", 10),
                    ("of null", 12),
                    // C / C++
                    ("segmentation fault", 14),
                    ("segfault", 12),
                    ("exc_bad_access", 14),
                    ("access violation", 12),
                    ("dereferencing a null pointer", 18),
                ]
            ),

            // ─── Arithmetic Exception / Division by Zero ────────────
            PatternRule(
                errorType: "Arithmetic Exception",
                id: "arithmetic-exception",
                language: nil,
                explanation: "Your code is dividing a number by zero, which is mathematically undefined and crashes the program.",
                phrases: [
                    ("division by zero", 24),
                    ("divide by zero", 24),
                    ("zerodivisionerror", 24),
                    ("arithmeticexception", 22),
                    ("arithmetic exception", 20),
                    ("integer division or modulo by zero", 22),
                    ("/ by zero", 20),
                    ("divided by zero", 20),
                    ("divisionbyzero", 18),
                    ("inf", 4),
                    ("nan", 4),
                    // Java
                    ("java.lang.arithmeticexception", 24),
                    // Python
                    ("zerodivisionerror: division by zero", 24),
                    ("zerodivisionerror: integer division", 22),
                    ("zerodivisionerror: float division", 20),
                    // C / C++
                    ("floating point exception", 18),
                    ("sigfpe", 16),
                    // Swift
                    ("division by zero", 24),
                    // JavaScript
                    ("infinity", 6),
                ]
            ),

            // ─── Index Out of Bounds ────────────────────────────────
            PatternRule(
                errorType: "Index Out of Bounds",
                id: "index out of bounds",
                language: nil,
                explanation: "You're trying to access an element at a position that doesn't exist in the array or list. Check the array length first.",
                phrases: [
                    ("index out of range", 24),
                    ("index out of bounds", 24),
                    ("indexoutofboundsexception", 24),
                    ("list index out of range", 24),
                    ("subscript out of range", 22),
                    ("array index out of bounds", 24),
                    ("out of range", 16),
                    ("out of bounds", 16),
                    ("arrayindexoutofboundsexception", 24),
                    ("stringindexoutofboundsexception", 22),
                    ("indexerror", 18),
                    ("range check error", 16),
                    // Swift
                    ("fatal error: index out of range", 24),
                    ("swift/contiguousarraybuffer.swift", 14),
                    // Python
                    ("indexerror: list index out of range", 24),
                    ("indexerror: string index out of range", 22),
                    ("indexerror: tuple index out of range", 22),
                    // Java
                    ("java.lang.arrayindexoutofboundsexception", 24),
                    ("java.lang.stringindexoutofboundsexception", 22),
                    // JavaScript
                    ("undefined is not an object", 8),
                    // C / C++
                    ("buffer overflow", 10),
                    ("buffer overrun", 10),
                    // Rust
                    ("index out of bounds: the len is", 22),
                    ("panicked at 'index out of bounds", 22),
                ]
            ),

            // ─── Infinite Loop ──────────────────────────────────────
            PatternRule(
                errorType: "Infinite Loop",
                id: "Infinite loop",
                language: nil,
                explanation: "Your loop never stops because its exit condition is never met. Check your loop variable and condition.",
                phrases: [
                    ("infinite loop", 24),
                    ("execution timed out", 20),
                    ("time limit exceeded", 20),
                    ("loop does not terminate", 20),
                    ("maximum execution time", 18),
                    ("timed out", 14),
                    ("timeout", 10),
                    ("program timed out", 16),
                    ("time exceeded", 14),
                    ("execution timeout", 16),
                    ("tle", 8),
                    ("watchdog timeout", 14),
                    // Xcode
                    ("the operation couldn't be completed", 6),
                    ("took too long", 12),
                    // Online judges
                    ("runtime error (time limit)", 16),
                ]
            ),

            // ─── Stack Overflow ─────────────────────────────────────
            PatternRule(
                errorType: "Stack Overflow",
                id: "Stack overflow",
                language: nil,
                explanation: "A function keeps calling itself without stopping (infinite recursion), overflowing the call stack.",
                phrases: [
                    ("stack overflow", 24),
                    ("stackoverflowerror", 24),
                    ("too much recursion", 22),
                    ("maximum call stack size exceeded", 24),
                    ("recursion depth exceeded", 20),
                    ("maximum recursion depth exceeded", 22),
                    ("recursionerror", 20),
                    ("stack level too deep", 18),
                    ("stack depth exceeded", 16),
                    // Swift / C / C++
                    ("thread 1: exc_bad_access (code=2", 18),
                    ("stack overflow", 24),
                    // Java
                    ("java.lang.stackoverflowerror", 24),
                    // Python
                    ("recursionerror: maximum recursion depth exceeded", 24),
                    // JavaScript
                    ("rangeerror: maximum call stack size exceeded", 24),
                    ("internalerror: too much recursion", 22),
                    // Ruby
                    ("systemstackerror", 18),
                    // Rust
                    ("thread 'main' has overflowed its stack", 20),
                ]
            ),

            // ─── Memory Leak / Out of Memory ────────────────────────
            PatternRule(
                errorType: "Memory Leak",
                id: "memory-leak",
                language: nil,
                explanation: "Your app is using too much memory, either from a leak (unreleased objects) or allocating more than available.",
                phrases: [
                    ("memory leak", 22),
                    ("out of memory", 22),
                    ("outofmemoryerror", 22),
                    ("retain cycle", 20),
                    ("memory pressure", 16),
                    ("terminated due to memory", 20),
                    ("memory warning", 16),
                    ("memory usage", 10),
                    ("memoryerror", 20),
                    ("killed", 6),
                    ("oom", 10),
                    // Swift / iOS
                    ("received memory warning", 18),
                    ("jetsam", 14),
                    ("memory issue", 12),
                    ("strong reference cycle", 18),
                    // Java
                    ("java.lang.outofmemoryerror", 24),
                    ("gc overhead limit exceeded", 18),
                    ("java heap space", 16),
                    // Python
                    ("memoryerror", 20),
                    // C / C++
                    ("malloc failed", 14),
                    ("allocation failed", 14),
                    ("bad_alloc", 16),
                    // JavaScript
                    ("javascript heap out of memory", 20),
                    ("allocation failure", 14),
                ]
            ),

            // ─── Thread Deadlock / Race Condition ───────────────────
            PatternRule(
                errorType: "Thread Deadlock",
                id: "thread-deadlock",
                language: nil,
                explanation: "Two or more threads are waiting for each other to finish, creating a deadlock where nothing can proceed.",
                phrases: [
                    ("deadlock", 22),
                    ("thread deadlock", 22),
                    ("race condition", 20),
                    ("dispatch_sync called on queue", 20),
                    ("data race", 18),
                    ("thread sanitizer", 16),
                    ("concurrent modification", 16),
                    ("concurrentmodificationexception", 20),
                    ("threading violation", 16),
                    // Swift / iOS
                    ("main thread checker", 16),
                    ("was not called on the main thread", 16),
                    ("exc_bad_access", 10),
                    ("swift access race", 16),
                    ("simultaneous accesses", 18),
                    ("exclusivity violation", 16),
                    // Java
                    ("java.util.concurrentmodificationexception", 22),
                    ("thread-", 4),
                    ("monitor", 4),
                    // Python
                    ("rlock", 8),
                    ("threading.lock", 10),
                    // Go
                    ("fatal error: all goroutines are asleep", 20),
                    ("concurrent map", 16),
                ]
            ),
        ]

        // ── Language detection ──
        let detectedLanguage = detectLanguage(from: lowText)

        // ── Score each rule ──
        var bestMatch: (rule: PatternRule, score: Int)?

        for rule in rules {
            var score = 0
            for (phrase, weight) in rule.phrases {
                if lowText.contains(phrase.lowercased()) {
                    score += weight
                }
            }
            if score > 0, bestMatch == nil || score > bestMatch!.score {
                bestMatch = (rule, score)
            }
        }

        if let match = bestMatch, match.score >= 10 {
            return ClassificationResult(
                language: match.rule.language ?? detectedLanguage,
                errorType: match.rule.errorType,
                explanation: match.rule.explanation,
                matchedErrorId: match.rule.id
            )
        }

        return ClassificationResult(
            language: detectedLanguage,
            errorType: "Unrecognized Error",
            explanation: "We couldn't identify this error. Try a clearer photo with the full error message visible.",
            matchedErrorId: nil
        )
    }

    // MARK: - Language Detection

    /// Detects the programming language from OCR text by looking for
    /// language-specific keywords, file extensions, and error patterns.
    private func detectLanguage(from text: String) -> String {
        let lowText = text.lowercased()

        let languageSignals: [(language: String, signals: [String], weight: Int)] = [
            // Swift
            ("Swift", ["swift", ".swift", "var ", "let ", "guard ", "func ", "struct ", "enum ", "@objc",
                        "@state", "@published", "swiftui", "uikit", "xcode", "optional(",
                        "unwrapping", "viewcontroller", "iboutlet", "ibaction"], 3),

            // Python
            ("Python", ["python", ".py", "traceback", "def ", "elif ", "import ", "from ",
                         "self.", "print(", "__init__", "__main__", "nonetype",
                         "indentation", "pip ", "python3", "except:", "raise "], 3),

            // Java
            ("Java", ["java", ".java", "public class", "public static void main",
                       "system.out", "java.lang.", "java.util.", "javac",
                       "throws ", "extends ", "implements "], 3),

            // JavaScript / TypeScript
            ("JavaScript", ["javascript", ".js", ".ts", "typescript", "node ",
                             "console.log", "const ", "undefined", "npm ",
                             "module.exports", "require(", "async function",
                             "promise", "callback", "=> {"], 3),

            // C / C++
            ("C/C++", [".c", ".cpp", ".h", "#include", "int main(", "printf(",
                        "stdio.h", "iostream", "std::", "nullptr", "segfault",
                        "gcc", "g++", "clang", "malloc", "free("], 3),

            // Kotlin
            ("Kotlin", ["kotlin", ".kt", "fun ", "val ", "var ", "println(",
                         "kotlinx", "coroutine", "suspend fun"], 3),

            // Rust
            ("Rust", ["rust", ".rs", "fn ", "let mut", "impl ", "cargo",
                       "unwrap()", "panicked at", "borrow checker"], 3),

            // Go
            ("Go", [".go", "func main()", "fmt.", "package main", "goroutine",
                     "go run", "go build"], 3),
        ]

        var scores: [String: Int] = [:]
        for entry in languageSignals {
            for signal in entry.signals {
                if lowText.contains(signal.lowercased()) {
                    scores[entry.language, default: 0] += entry.weight
                }
            }
        }

        if let best = scores.max(by: { $0.value < $1.value }), best.value >= 3 {
            return best.key
        }

        return "Unknown"
    }
}
