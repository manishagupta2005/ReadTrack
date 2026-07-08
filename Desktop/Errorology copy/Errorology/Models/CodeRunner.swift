import Foundation

// MARK: - Code Run Result
/// The result of executing code via Judge0 (RapidAPI).
struct CodeRunResult {
    let output: String
    let error: String
    let success: Bool
}

// MARK: - Code Runner
/// Executes arbitrary code remotely via the Judge0 CE API (RapidAPI).
/// Thread-safe (`actor`) and reusable across any screen / language.
///
/// API keys are read from `Secrets.swift` (gitignored) so they never leak.
actor CodeRunner {

    // MARK: - Judge0 API Endpoint
    private let endpoint = URL(string: "https://judge0-ce.p.rapidapi.com/submissions?base64_encoded=false&wait=true")!

    // MARK: - Language → Judge0 Language ID Mapping
    /// Maps language identifiers (lowercase) to Judge0's numeric language IDs.
    /// Full list: https://ce.judge0.com/languages
    static let languageIDs: [String: Int] = [
        "python":       71,   // Python 3
        "python3":      71,
        "java":         62,   // Java (OpenJDK 13.0.1)
        "javascript":   63,   // JavaScript (Node.js 12.14.0)
        "js":           63,
        "typescript":   74,   // TypeScript (3.7.4)
        "ts":           74,
        "c":            50,   // C (GCC 9.2.0)
        "cpp":          54,   // C++ (GCC 9.2.0)
        "c++":          54,
        "csharp":       51,   // C# (Mono 6.6.0.161)
        "c#":           51,
        "swift":        83,   // Swift (5.2.3)
        "go":           60,   // Go (1.13.5)
        "rust":         73,   // Rust (1.40.0)
        "ruby":         72,   // Ruby (2.7.0)
        "php":          68,   // PHP (7.4.1)
        "kotlin":       78,   // Kotlin (1.3.70)
        "bash":         46,   // Bash (5.0.0)
        "shell":        46,
        "lua":          64,   // Lua (5.3.5)
        "perl":         85,   // Perl (5.28.1)
        "r":            80,   // R (4.0.0)
        "scala":        81,   // Scala (2.13.2)
        "haskell":      61,   // Haskell (GHC 8.8.1)
        "dart":         90,   // Dart (2.19.2)
        "pascal":       67,   // Pascal (FPC 3.0.4)
        "sql":          82,   // SQL (SQLite 3.27.2)
    ]

    // MARK: - Canonical Language Name
    /// Normalises aliases (e.g. "c++" → "cpp", "js" → "javascript").
    private static func canonicalLanguage(_ lang: String) -> String {
        let lower = lang.lowercased()
        switch lower {
        case "c++":     return "cpp"
        case "c#":      return "csharp"
        case "js":      return "javascript"
        case "ts":      return "typescript"
        case "python3": return "python"
        case "shell":   return "bash"
        default:        return lower
        }
    }

    // MARK: - Run Code
    /// Sends the user's code to Judge0 via RapidAPI and returns the result.
    ///
    /// - Parameters:
    ///   - code: The source code to execute.
    ///   - language: The programming language (e.g. "swift", "python", "java").
    /// - Returns: A `CodeRunResult` with output, error text, and a success flag.
    func runCode(code: String, language: String) async -> CodeRunResult {
        let lang = Self.canonicalLanguage(language)

        // Look up the Judge0 language ID
        guard let languageID = Self.languageIDs[lang]
                             ?? Self.languageIDs[language.lowercased()] else {
            return CodeRunResult(
                output: "",
                error: "Unsupported language: \"\(language)\". Add its Judge0 ID to CodeRunner.languageIDs.",
                success: false
            )
        }

        // Validate API key is configured
        let apiKey = Secrets.rapidAPIKey
        guard apiKey != "YOUR_RAPIDAPI_KEY_HERE" && !apiKey.isEmpty else {
            return CodeRunResult(
                output: "",
                error: "API key not configured. Open Secrets.swift and paste your RapidAPI key.",
                success: false
            )
        }

        // Build the JSON payload
        let payload: [String: Any] = [
            "source_code": code,
            "language_id": languageID
        ]

        guard let jsonData = try? JSONSerialization.data(withJSONObject: payload) else {
            return CodeRunResult(output: "", error: "Failed to encode request.", success: false)
        }

        // Build the request with RapidAPI headers
        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue("application/json",      forHTTPHeaderField: "Content-Type")
        request.setValue(apiKey,                   forHTTPHeaderField: "X-RapidAPI-Key")
        request.setValue(Secrets.rapidAPIHost,     forHTTPHeaderField: "X-RapidAPI-Host")
        request.httpBody = jsonData
        request.timeoutInterval = 30

        do {
            let (data, response) = try await URLSession.shared.data(for: request)

            // Check HTTP status
            if let httpResponse = response as? HTTPURLResponse {
                switch httpResponse.statusCode {
                case 200...299:
                    break // success — continue parsing
                case 401:
                    return CodeRunResult(
                        output: "",
                        error: "Invalid API key. Check your RapidAPI key in Secrets.swift.",
                        success: false
                    )
                case 403:
                    return CodeRunResult(
                        output: "",
                        error: "Access denied. Make sure you're subscribed to Judge0 CE on RapidAPI.",
                        success: false
                    )
                case 429:
                    return CodeRunResult(
                        output: "",
                        error: "Rate limit exceeded. You've hit the free tier limit — try again in a minute.",
                        success: false
                    )
                default:
                    let body = String(data: data, encoding: .utf8) ?? "No response body"
                    return CodeRunResult(
                        output: "",
                        error: "API error (HTTP \(httpResponse.statusCode)): \(body)",
                        success: false
                    )
                }
            }

            // Parse JSON response
            guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
                return CodeRunResult(
                    output: "",
                    error: "Unexpected response format from Judge0.",
                    success: false
                )
            }

            // Extract fields
            let stdout        = (json["stdout"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            let stderr        = (json["stderr"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            let compileOutput = (json["compile_output"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            let message       = (json["message"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)

            // Status object → description (e.g. "Accepted", "Compilation Error", "Runtime Error")
            let statusDesc: String
            if let statusObj = json["status"] as? [String: Any] {
                statusDesc = statusObj["description"] as? String ?? "Unknown"
            } else {
                statusDesc = "Unknown"
            }

            // Determine success: status must be "Accepted" AND no stderr/compile errors
            let isAccepted = statusDesc == "Accepted"
            let hasErrors  = !stderr.isEmpty || !compileOutput.isEmpty
            let isSuccess  = isAccepted && !hasErrors

            // Build the error string from all error sources
            var errorParts: [String] = []
            if !compileOutput.isEmpty { errorParts.append(compileOutput) }
            if !stderr.isEmpty        { errorParts.append(stderr) }
            if !message.isEmpty       { errorParts.append(message) }
            if !isAccepted && errorParts.isEmpty {
                errorParts.append("Status: \(statusDesc)")
            }
            let errorString = errorParts.joined(separator: "\n")

            return CodeRunResult(
                output: stdout,
                error:  errorString,
                success: isSuccess
            )

        } catch let error as URLError where error.code == .timedOut {
            return CodeRunResult(output: "", error: "Request timed out. Check your connection and try again.", success: false)
        } catch let error as URLError where error.code == .notConnectedToInternet {
            return CodeRunResult(output: "", error: "No internet connection.", success: false)
        } catch {
            return CodeRunResult(output: "", error: "Network error: \(error.localizedDescription)", success: false)
        }
    }
}
