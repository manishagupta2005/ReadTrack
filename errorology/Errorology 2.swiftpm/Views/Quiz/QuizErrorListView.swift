import SwiftUI

struct QuizErrorListView: View {
    @EnvironmentObject var userData: UserData
    let category: ErrorCategory
    
    var filteredErrors: [ErrorItem] {
        ErrorData.allErrors.filter { $0.category == category }
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                ForEach(filteredErrors.indices, id: \.self) { index in
                    let error = filteredErrors[index]
                    NavigationLink(destination: QuizQuestionView(error: error)) {
                        QuizErrorListRowView(error: error)
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                    if index < filteredErrors.count - 1 {
                        Divider()
                            .overlay(Color.white.opacity(0.1))
                            .padding(.horizontal, 20)
                    }
                }
                
                Divider()
                    .overlay(Color.white.opacity(0.1))
                    .padding(.horizontal, 20)
                
                let isMasteryUnlocked = userData.isCategoryFullyCompleted(for: category)
                let masteryItem = ErrorData.masteryQuiz(for: category)
                
                if isMasteryUnlocked {
                    NavigationLink(destination: MasteryQuizView(category: category)) {
                        QuizErrorListRowView(error: masteryItem)
                    }
                    .buttonStyle(PlainButtonStyle())
                } else {
                    QuizErrorListRowView(error: masteryItem, isLockedOverride: true)
                }
            }
            .background(
                RoundedRectangle(cornerRadius: 32)
                    .fill(Color.white.opacity(0.05))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 32)
                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
            )
            .padding(20)
        }
        .background(PremiumBackground())
        .navigationTitle(category.rawValue)
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct QuizErrorListRowView: View {
    let error: ErrorItem
    var isLockedOverride: Bool = false
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: error.animationType.iconName)
                .font(.title2)
                .foregroundColor(.accentColor)
                .frame(width: 32)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(error.title)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Text(isLockedOverride ? "Unlock all badges to play" : (error.quizQuestions.isEmpty ? "Coming Soon" : "Tap to start quiz"))
                    .font(.subheadline)
                    .foregroundColor((error.quizQuestions.isEmpty || isLockedOverride) ? .secondary.opacity(0.5) : .secondary)
            }
            
            Spacer()
            
            if !error.quizQuestions.isEmpty && !isLockedOverride {
                Image(systemName: "chevron.right")
                    .foregroundColor(.secondary.opacity(0.3))
                    .font(.footnote.weight(.semibold))
            } else {
                Image(systemName: "lock.fill")
                    .foregroundColor(.secondary.opacity(0.3))
                    .font(.footnote)
            }
        }
        .padding(20)
        .contentShape(Rectangle())
        .opacity((error.quizQuestions.isEmpty || isLockedOverride) ? 0.6 : 1.0)
    }
}

#Preview {
    NavigationStack {
        QuizErrorListView(category: .compileTime)
    }
}
