import SwiftUI

struct MasteryQuizView: View {
    @EnvironmentObject var userData: UserData
    @Environment(\.dismiss) var dismiss
    
    let category: ErrorCategory
    
    // We pass a dummy ErrorItem to QuizResultView for the badge logic
    var dummyMasteryError: ErrorItem {
        ErrorData.masteryQuiz(for: category)
    }
    
    var questions: [MasteryQuestion] {
        MasteryData.questions[category] ?? []
    }
    
    @State private var currentQuestionIndex = 0
    @State private var score = 0
    @State private var isFinished = false
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            if questions.isEmpty {
                Text("No questions found.")
                    .foregroundColor(.white)
            } else {
                TabView(selection: $currentQuestionIndex) {
                    ForEach(0..<questions.count, id: \.self) { index in
                        let question = questions[index]
                        let isLast = index == (questions.count - 1)
                        MasteryQuestionPage(
                            question: question,
                            isLastQuestion: isLast,
                            onValidate: { (isCorrect: Bool) in
                                if isCorrect { score += 1 }
                            },
                            onNext: {
                                nextQuestion()
                            }
                        )
                        .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .always))
            }
        }
        .navigationTitle("\(category.rawValue) Mastery")
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(isPresented: Binding(get: { isFinished && score == questions.count }, set: { _ in })) {
            QuizResultView(error: dummyMasteryError, score: score, total: questions.count) {
                isFinished = false
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    dismiss()
                }
            }
            .environmentObject(userData)
        }
        .overlay {
            if isFinished && score < questions.count {
                Color.black.opacity(0.3)
                    .ignoresSafeArea()
                    .onTapGesture {}
                
                QuizResultView(error: dummyMasteryError, score: score, total: questions.count) {
                    isFinished = false
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                        dismiss()
                    }
                }
                .environmentObject(userData)
                .transition(.opacity)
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
                isFinished = true
            }
        }
    }
}

struct MasteryQuestionPage: View {
    let question: MasteryQuestion
    let isLastQuestion: Bool
    let onValidate: (Bool) -> Void
    let onNext: () -> Void
    
    @State private var hasSubmitted: Bool = false
    @State private var isCorrect: Bool = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                // Header
                Text(question.text)
                    .font(.title3.weight(.bold))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 32)
                
                // Question Type Content
                Group {
                    switch question.type {
                    case .mcq(let options, let correctIndex):
                        MCQInteractionView(
                            options: options,
                            correctIndex: correctIndex,
                            hasSubmitted: $hasSubmitted,
                            isCorrect: $isCorrect
                        )
                    case .matching(let pairs):
                        MatchingInteractionView(
                            pairs: pairs,
                            hasSubmitted: $hasSubmitted,
                            isCorrect: $isCorrect
                        )
                    case .codeSnippet(let codeWithBlank, let choices, let correctIndex):
                        CodeSnippetInteractionView(
                            codeWithBlank: codeWithBlank,
                            choices: choices,
                            correctIndex: correctIndex,
                            hasSubmitted: $hasSubmitted,
                            isCorrect: $isCorrect
                        )
                    }
                }
                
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
                    if hasSubmitted {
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
            }
            .padding(.bottom, 40)
        }
        .onChange(of: hasSubmitted) { _, newValue in
            if newValue {
                onValidate(isCorrect)
            }
        }
    }
}

// MARK: - Interactions

struct MCQInteractionView: View {
    let options: [String]
    let correctIndex: Int
    @Binding var hasSubmitted: Bool
    @Binding var isCorrect: Bool
    
    @State private var selectedOption: Int? = nil
    
    var body: some View {
        VStack(spacing: 12) {
            ForEach(options.indices, id: \.self) { index in
                Button {
                    if !hasSubmitted {
                        withAnimation {
                            selectedOption = index
                            isCorrect = (index == correctIndex)
                            hasSubmitted = true
                        }
                    }
                } label: {
                    Text(options[index])
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(optionTextColor(for: index))
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(optionBackgroundColor(for: index))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(optionBorderColor(for: index), lineWidth: 1))
                }
                .disabled(hasSubmitted)
            }
        }
        .padding(.horizontal, 20)
    }
    
    private func optionBackgroundColor(for index: Int) -> Color {
        if !hasSubmitted { return Color(white: 0.05) }
        if index == correctIndex { return Color.green.opacity(0.15) }
        if index == selectedOption { return Color.red.opacity(0.15) }
        return Color(white: 0.05)
    }
    private func optionTextColor(for index: Int) -> Color {
        if !hasSubmitted { return .white }
        if index == correctIndex { return .green }
        if index == selectedOption { return .red }
        return .white
    }
    private func optionBorderColor(for index: Int) -> Color {
        if !hasSubmitted { return Color.white.opacity(0.05) }
        if index == correctIndex { return .green.opacity(0.5) }
        if index == selectedOption { return .red.opacity(0.5) }
        return Color.white.opacity(0.05)
    }
}

struct CodeSnippetInteractionView: View {
    let codeWithBlank: String
    let choices: [String]
    let correctIndex: Int
    @Binding var hasSubmitted: Bool
    @Binding var isCorrect: Bool
    
    var body: some View {
        VStack(spacing: 24) {
            SnippetCodeView(code: codeWithBlank)
                .padding(.horizontal, 20)
            
            MCQInteractionView(
                options: choices,
                correctIndex: correctIndex,
                hasSubmitted: $hasSubmitted,
                isCorrect: $isCorrect
            )
        }
    }
}

struct MatchingInteractionView: View {
    let pairs: [MatchingPair]
    @Binding var hasSubmitted: Bool
    @Binding var isCorrect: Bool
    
    @State private var shuffledTerms: [MatchingPair] = []
    @State private var shuffledDefs: [MatchingPair] = []
    
    @State private var selectedTermId: UUID? = nil
    @State private var selectedDefId: UUID? = nil
    
    @State private var matches: [UUID: UUID] = [:] // term ID -> def ID
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Tap a term, then tap its match. Tap again to undo.")
                .font(.footnote)
                .foregroundColor(.white.opacity(0.5))
            
            HStack(alignment: .top, spacing: 16) {
                // Left Column (Terms)
                VStack(spacing: 12) {
                    ForEach(shuffledTerms) { pair in
                        MatchingCell(
                            text: pair.term,
                            isSelected: selectedTermId == pair.id,
                            isMatched: matches[pair.id] != nil,
                            isCorrect: hasSubmitted ? matches[pair.id] == pair.id : nil,
                            color: .orange
                        )
                        .onTapGesture {
                            if !hasSubmitted {
                                if matches[pair.id] != nil {
                                    withAnimation { _ = matches.removeValue(forKey: pair.id) }
                                } else {
                                    selectedTermId = pair.id
                                    checkMatch()
                                }
                            }
                        }
                    }
                }
                
                // Right Column (Definitions)
                VStack(spacing: 12) {
                    ForEach(shuffledDefs) { pair in
                        let matchedTermId = matches.first(where: { $0.value == pair.id })?.key
                        MatchingCell(
                            text: pair.definition,
                            isSelected: selectedDefId == pair.id,
                            isMatched: matchedTermId != nil,
                            isCorrect: hasSubmitted ? matchedTermId == pair.id : nil,
                            color: .blue
                        )
                        .onTapGesture {
                            if !hasSubmitted {
                                if let mId = matchedTermId {
                                    withAnimation { _ = matches.removeValue(forKey: mId) }
                                } else {
                                    selectedDefId = pair.id
                                    checkMatch()
                                }
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 16)
        }
        .onAppear {
            shuffledTerms = pairs.shuffled()
            shuffledDefs = pairs.shuffled()
        }
        .onChange(of: matches) { _, newValue in
            if newValue.count == pairs.count && !hasSubmitted {
                withAnimation {
                    hasSubmitted = true
                    var allCorrect = true
                    for pair in pairs {
                        if newValue[pair.id] != pair.id {
                            allCorrect = false
                            break
                        }
                    }
                    isCorrect = allCorrect
                }
            }
        }
    }
    
    private func checkMatch() {
        if let tId = selectedTermId, let dId = selectedDefId {
            withAnimation {
                matches[tId] = dId
                selectedTermId = nil
                selectedDefId = nil
            }
        }
    }
}

struct MatchingCell: View {
    let text: String
    let isSelected: Bool
    let isMatched: Bool
    let isCorrect: Bool?
    let color: Color
    
    var body: some View {
        Text(text)
            .font(.system(size: 14, weight: .medium))
            .foregroundColor(.white)
            .multilineTextAlignment(.center)
            .padding()
            .frame(maxWidth: .infinity, minHeight: 70)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(backgroundColor)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(borderColor, lineWidth: isSelected ? 2 : 1)
            )
            .opacity(isMatched && isCorrect == nil ? 0.4 : 1.0)
    }
    
    private var backgroundColor: Color {
        if let correct = isCorrect {
            return correct ? Color.orange.opacity(0.15) : Color.orange.opacity(0.15)
        }
        return isSelected ? color.opacity(0.3) : Color(white: 0.1)
    }
    
    private var borderColor: Color {
        if let correct = isCorrect {
            return correct ? Color.orange.opacity(0.5) : Color.orange.opacity(0.5)
        }
        return isSelected ? color.opacity(0.8) : Color.white.opacity(0.1)
    }
}
