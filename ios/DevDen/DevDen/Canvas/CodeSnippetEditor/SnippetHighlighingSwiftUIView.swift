////
////  SnippetHighlighingSwiftUIView.swift
////  DevDen
////
////  Created by Kartik Kaushik on 13/02/26.
////
//
//import SwiftUI
//import SwiftSyntax
//import SwiftParser
// 
//extension AttributedString {
//    static func highlight(code: String) -> AttributedString {
//        var highlightedString = AttributedString(code)
//
//        // Parse the code into tokens using SwiftParser/SwiftSyntax
//        let sourceFile = Parser.parse(source: code)
//        let tokens = sourceFile.tokens(viewMode: .sourceAccurate)
//
//        // Iterate tokens and colorize ranges in the attributed string
//        for token in tokens {
//            // 1. Choose color based on token kind
//            let color: Color = {
//                switch token.tokenKind {
//                case .keyword(_):
//                    return Color(red: 155/255, green: 35/255, blue: 147/255) // purple-ish for keywords
//                case .stringLiteral(_):
//                    return Color(red: 196/255, green: 26/255, blue: 22/255) // red for strings
//                case .integerLiteral(_), .floatingLiteral(_):
//                    return Color(red: 28/255, green: 0/255, blue: 207/255) // blue for numbers
//                case .identifier(_):
//                    return Color.primary
//                case .operator(_):
//                    return Color.orange
//                case .lineComment(_), .blockComment(_), .docLineComment(_), .docBlockComment(_):
//                    return Color.gray
//                default:
//                    return Color.primary
//                }
//            }()
//
//            // 2. Convert UTF-8 offsets to AttributedString.Index within highlightedString
//            let startUTF8 = code.utf8.index(code.utf8.startIndex, offsetBy: token.position.utf8Offset)
//            let endUTF8 = code.utf8.index(code.utf8.startIndex, offsetBy: token.endPosition.utf8Offset)
//            if let lowerBound = AttributedString.Index(startUTF8, within: highlightedString),
//               let upperBound = AttributedString.Index(endUTF8, within: highlightedString) {
//                // 3. Apply color to the token's range
//                highlightedString[lowerBound..<upperBound].foregroundColor = color
//            }
//        }
//
//        // Set a monospaced font for overall code readability
//        highlightedString.font = .system(.body, design: .monospaced)
//        return highlightedString
//    }
//
//    static func highlight(markdown: String) -> AttributedString {
//        // Try to parse Markdown into an AttributedString. If it fails, return plain.
//        guard var highlightedString = try? AttributedString(markdown: markdown) else {
//            return AttributedString(markdown)
//        }
//
//        // Handle inline code via inlinePresentationIntent == .code
//        for run in highlightedString.runs {
//            if run.inlinePresentationIntent == .code {
//                let code = String(highlightedString[run.range].characters)
//                let highlightedCode = highlight(code: code)
//                highlightedString.replaceSubrange(run.range, with: highlightedCode)
//            }
//        }
//
//        // Handle code blocks via presentationIntent components
//        // We need to iterate again because ranges may have changed after replacements
//        var currentIndex = highlightedString.startIndex
//        while currentIndex < highlightedString.endIndex {
//            let run = highlightedString.runs[currentIndex]
//            if let presentationIntent = run.presentationIntent {
//                var containsCodeBlock = false
//                var languageHint: String? = nil
//                for component in presentationIntent.components {
//                    if case .codeBlock(let hint) = component.kind {
//                        containsCodeBlock = true
//                        languageHint = hint
//                        break
//                    }
//                }
//                if containsCodeBlock {
//                    let codeText = String(highlightedString[run.range].characters)
//                    // Workaround: ensure separation from previous paragraph with a line separator
//                    var replacement = highlight(code: codeText)
//                    replacement.insert("\u{2028}", at: replacement.startIndex)
//                    highlightedString.replaceSubrange(run.range, with: replacement)
//                    // Move currentIndex to the end of the replaced range safely
//                    if let after = highlightedString.index(run.range.lowerBound, offsetByCharacters: replacement.characters.count, limitedBy: highlightedString.endIndex) {
//                        currentIndex = after
//                        continue
//                    }
//                }
//            }
//            highlightedString.formIndex(after: &currentIndex)
//        }
//
//        return highlightedString
//    }
//}
//
//struct SnippetHighlighingSwiftUIView: View {
//    @State private var attributedString: AttributedString = ""
//    private let sampleCode = """
//       struct Person {
//           let name: String
//           var age: Int = 25
//       
//           func greet() -> String {
//               return "Hello, \\(name)!"
//           }
//       }
//       """
//    
//    var body: some View {
//        Text(attributedString)
//            .onAppear {
//                // Example: directly highlight Swift code
//                // attributedString = AttributedString.highlight(code: sampleCode)
//                
//                // Example: highlight code inside Markdown (inline and code blocks)
//                let markdown = """
//                   Write `print(\"Hello, World!\")` and check the console output.
//                   Write this code and check the console output:\u{2028}
//                   
//                       print(\"Hello, World!\")
//
//                   Write this code and check the console output:
//                   ```swift
//                   print(\"Hello, World!\")
//"""
//            }}
//}
//#Preview {
//    SnippetHighlighingSwiftUIView(attributedString: "asdj")
//}
//
