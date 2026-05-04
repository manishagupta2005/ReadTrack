import SwiftUI

struct QuizQuestionView: View {
    @EnvironmentObject var userData: UserData
    @Environment(\.dismiss) var dismiss
    
    let error: ErrorItem
    
    var questions: [QuizQuestion] {
        error.quizQuestions
    }
    
    @State private var currentQuestionIndex = 0
    @State private var score = 0
    @State private var isFinished = false
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            if questions.isEmpty {
                VStack(spacing: 20) {
                    Image(systemName: "questionmark.folder")
                        .font(.largeTitle)
                        .scaleEffect(2.0)
                        .foregroundColor(.gray)
                    Text("No questions available for this category yet.")
                        .font(.headline)
                        .foregroundColor(.secondary)
                }
            } else {
                TabView(selection: $currentQuestionIndex) {
                    ForEach(0..<questions.count, id: \.self) { questionIndex in
                        let q = questions[questionIndex]
                        QuestionPage(
                            question: q,
                            isLastQuestion: questionIndex == questions.count - 1,
                            onValidate: { isCorrect in
                                if isCorrect { score += 1 }
                            },
                            onNext: {
                                nextQuestion()
                            }
                        )
                        .tag(questionIndex)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .always))
                .onAppear {
                    UIPageControl.appearance().currentPageIndicatorTintColor = UIColor(.accentColor)
                    UIPageControl.appearance().pageIndicatorTintColor = UIColor.systemGray4
                }
            }
        }
        .navigationTitle(isFinished ? "" : "\(error.title) Quiz")
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(isPresented: $isFinished) {
            QuizResultView(error: error, score: score, total: questions.count) {
                isFinished = false
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    dismiss()
                }
            }
        }
    }
    
    private func nextQuestion() {
        if currentQuestionIndex < questions.count - 1 {
            withAnimation {
                currentQuestionIndex += 1
            }
        } else {
            withAnimation {
                userData.completeQuiz(for: error, score: Int((Double(score) / Double(questions.count)) * 100))
                isFinished = true
            }
        }
    }
}

private struct QuestionPage: View {
    let question: QuizQuestion
    let isLastQuestion: Bool
    let onValidate: (Bool) -> Void
    let onNext: () -> Void
    
    @State private var selectedOption: Int? = nil
    @State private var hasSubmitted: Bool = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                // Header + Code
                let parts = splitText(question.text)
                VStack(spacing: 16) {
                    Text(parts.title)
                        .font(.title3.weight(.bold))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                        .fixedSize(horizontal: false, vertical: true)
                        
                    if !parts.codeBody.isEmpty {
                        SnippetCodeView(code: parts.codeBody)
                    }
                }
                .padding(.top, 32)
                
                // Options
                VStack(spacing: 12) {
                    ForEach(question.options.indices, id: \.self) { index in
                        Button {
                            if !hasSubmitted {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                    selectedOption = index
                                }
                            }
                        } label: {
                            HStack {
                                Text(question.options[index])
                                    .font(.system(size: 15, weight: .medium))
                                    .foregroundColor(optionTextColor(for: index))
                                    .multilineTextAlignment(.leading)
                                Spacer()
                                if hasSubmitted {
                                    if index == question.correctAnswerIndex {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundColor(.green)
                                    } else if index == selectedOption {
                                        Image(systemName: "xmark.circle.fill")
                                            .foregroundColor(.red)
                                    }
                                } else if index == selectedOption {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.orange)
                                }
                            }
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(optionBackgroundColor(for: index))
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .stroke(optionBorderColor(for: index), lineWidth: 1)
                            )
                        }
                        .disabled(hasSubmitted)
                    }
                }
                .padding(.horizontal, 20)
                
                if hasSubmitted {
                    // Explanation Section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("THE ANSWER")
                            .font(.caption.weight(.black))
                            .foregroundColor(.secondary)
                            .textCase(.uppercase)
                            .tracking(1.5)
                        
                        Text(question.explanation)
                            .font(.body)
                            .foregroundColor(.white.opacity(0.9))
                            .lineSpacing(6)
                    }
                    .padding(24)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(white: 0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .stroke(Color.white.opacity(0.05), lineWidth: 1)
                    )
                    .padding(.horizontal, 20)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
                
                // Controls Section
                VStack(spacing: 16) {
                    if !hasSubmitted {
                        Button {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                hasSubmitted = true
                                onValidate(selectedOption == question.correctAnswerIndex)
                            }
                        } label: {
                            Text("Submit Answer")
                                .font(.headline.weight(.bold))
                                .foregroundColor(selectedOption != nil ? .white : .white.opacity(0.3))
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(selectedOption != nil ? Color.orange : Color.white.opacity(0.05))
                                .clipShape(Capsule())
                        }
                        .disabled(selectedOption == nil)
                        .padding(.horizontal, 32)
                    } else {
                        Button {
                            onNext()
                        } label: {
                            Text(isLastQuestion ? "Finish Quiz" : "Next Question")
                                .font(.headline.weight(.bold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.orange)
                                .clipShape(Capsule())
                        }
                        .padding(.horizontal, 32)
                        .transition(.opacity)
                    }
                }
                .padding(.top, hasSubmitted ? 16 : 0)
            }
            .padding(.bottom, 40)
        }
    }
    
    private func splitText(_ text: String) -> (title: String, codeBody: String) {
        let lines = text.components(separatedBy: "\n")
        let title = lines.first ?? ""
        let codeBody = lines.dropFirst().joined(separator: "\n")
        return (title, codeBody)
    }
    
    // MARK: - Helpers for Option Styling
    private func optionBackgroundColor(for index: Int) -> Color {
        if !hasSubmitted {
            return index == selectedOption ? Color.orange.opacity(0.15) : Color(white: 0.05)
        }
        // Post-submit logic
        if index == question.correctAnswerIndex {
            return Color.green.opacity(0.15)
        } else if index == selectedOption {
            return Color.red.opacity(0.15)
        } else {
            return Color(white: 0.05)
        }
    }
    
    private func optionTextColor(for index: Int) -> Color {
        if !hasSubmitted {
            return index == selectedOption ? .orange : .white
        }
        // Post-submit logic
        if index == question.correctAnswerIndex {
            return .green
        } else if index == selectedOption {
            return .red
        } else {
            return .white
        }
    }
    
    private func optionBorderColor(for index: Int) -> Color {
        if !hasSubmitted {
            return index == selectedOption ? .orange.opacity(0.5) : Color.white.opacity(0.05)
        }
        // Post-submit logic
        if index == question.correctAnswerIndex {
            return .green.opacity(0.5)
        } else if index == selectedOption {
            return .red.opacity(0.5)
        } else {
            return Color.white.opacity(0.05)
        }
    }
}

struct SnippetCodeView: View {
    let code: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
             ForEach(Array(code.components(separatedBy: "\n").enumerated()), id: \.offset) { _, line in
                 syntaxHighlight(line)
             }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(white: 0.13))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.white.opacity(0.1), lineWidth: 1)
        )
    }
    
    private func syntaxHighlight(_ line: String) -> Text {
        var result = AttributedString("")
        let tokens = line.split(separator: " ", omittingEmptySubsequences: false)
        let isErrorMatchStr = line.hasPrefix("\"") && line.hasSuffix("\"")
        
        for (index, token) in tokens.enumerated() {
            let str = String(token)
            let space = (index == tokens.count - 1) ? "" : " "
            
            if isErrorMatchStr {
                var attrToken = AttributedString(str)
                attrToken.font = .system(size: 14, design: .monospaced)
                attrToken.foregroundColor = VSColor.string
                result.append(attrToken)
            } else {
                result.append(colorizeTokenToAttr(str))
            }
            
            if !space.isEmpty {
                var attrSpace = AttributedString(space)
                attrSpace.font = .system(size: 14, design: .monospaced)
                result.append(attrSpace)
            }
        }
        return Text(result)
    }

    private func colorizeTokenToAttr(_ token: String) -> AttributedString {
        var attr = AttributedString(token)
        attr.font = .system(size: 14, design: .monospaced)
        
        // Exact keyword matches
        let keywords = ["public", "static", "void", "class", "int", "new", "null", "if", "else", "while", "for", "return"]
        if keywords.contains(token) {
            attr.foregroundColor = VSColor.keyword
        } else if token.contains("\"") {
            attr.foregroundColor = VSColor.string
        } else if Int(token) != nil {
            attr.foregroundColor = VSColor.number
        } else if token.rangeOfCharacter(from: .punctuationCharacters) != nil && token.count == 1 {
            attr.foregroundColor = VSColor.punct
        } else if token.first?.isUppercase == true {
            attr.foregroundColor = VSColor.type
        } else if token.contains("(") || token.contains(".") {
            attr.foregroundColor = VSColor.method
        } else {
            attr.foregroundColor = VSColor.variable
        }
        
        return attr
    }
    
    private func colorizeToken(_ token: String) -> Text {
        let font = Font.footnote.monospaced()
        
        // Exact keyword matches
        let keywords = ["var", "let", "func", "if", "else", "while", "for", "return", "public", "static", "class"]
        if keywords.contains(token) { return Text(token).font(font).foregroundColor(VSColor.keyword) }
        
        // Exact types (stripping potential trailing punctuation)
        let exactTypes = ["String", "Int", "Double", "Bool", "String?", "Int?", "User", "User?"]
        let cleanToken = token.replacingOccurrences(of: ":", with: "").replacingOccurrences(of: ",", with: "")
        if exactTypes.contains(cleanToken) { 
            return Text(token).font(font).foregroundColor(VSColor.type) 
        }
        
        // Method calls
        if token.hasPrefix("print(") || token.hasPrefix("calculate") || token.hasPrefix("greet(") || token.hasPrefix("add(") || token.hasPrefix("count(") || token.hasPrefix("sayHi(") {
            return Text(token).font(font).foregroundColor(VSColor.method)
        }
        
        // Strings
        if token.contains("\"") {
            return Text(token).font(font).foregroundColor(VSColor.string)
        }
        
        // Numbers
        if Double(token.trimmingCharacters(in: .punctuationCharacters)) != nil {
             return Text(token).font(font).foregroundColor(VSColor.number)
        }
        
        // Specific Variables colored nicely manually
        let vars = ["age", "name", "Total", "total", "message", "count", "username", "score", "colors", "i", "array", "user", "x", "y", "z", "final", "divisor", "item", "limit", "data"]
        if vars.contains(cleanToken) {
            return Text(token).font(font).foregroundColor(VSColor.variable)
        }
        
        return Text(token).font(font).foregroundColor(VSColor.plain)
    }
}

#Preview {
    NavigationStack {
        QuizQuestionView(error: ErrorData.allErrors[0])
            .environmentObject(UserData())
    }
}
