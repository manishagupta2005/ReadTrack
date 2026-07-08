import SwiftUI

struct ErrorDetailView: View {
    let error: ErrorItem
    var fromScanner: Bool = false
    @EnvironmentObject var userData: UserData
    @Environment(\.dismiss) var dismiss

    @State private var showDetailsSheet = true
    @State private var showQuiz = false

    var body: some View {
        ZStack(alignment: .bottom) {
            Color(white: 0.05).ignoresSafeArea()

            // Full-screen animation
            simulationView(for: error.animationType)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .environment(\.onAnimationComplete, {
                    if !error.quizQuestions.isEmpty {
                        showQuiz = true
                    }
                })
        }
        .navigationTitle(error.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { showDetailsSheet = true } label: {
                    Image(systemName: "info.circle")
                }
                .buttonStyle(.plain)
            }
        }
        // Info sheet
        .sheet(isPresented: $showDetailsSheet) {
            ErrorExplanationSheet(error: error, userData: userData)
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        }

        .navigationDestination(isPresented: $showQuiz) {
            QuizQuestionView(error: error)
                .environmentObject(userData)
        }
    }

    @ViewBuilder
    private func simulationView(for type: AnimationType) -> some View {
        switch type {
        case .syntaxError:
            SyntaxErrorSimulationView()
        case .typeMismatch:
            TypeMismatchSimulationView()
        case .undeclaredVariable:
            UndeclaredVariableSimulationView()
        case .redeclarationVariable:
            RedeclarationVariableSimulationView()
        case .invalidFunctionCall:
            InvalidFunctionCallSimulationView()
        case .nullPointer:
            NullPointerSimulationView()
        case .outOfBounds:
            OutOfBoundsSimulationView()
        case .infiniteLoop:
            InfiniteLoopSimulationView()
        case .stackOverflow:
            StackOverflowSimulationView()
        case .divisionByZero:
            ArithmeticErrorSimulationView()
        case .memoryLeak:
            MemoryLeakSimulationView()
        case .threadDeadlock:
            ThreadDeadlockSimulationView()
        default:
            ZStack {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(Color.accentColor.opacity(0.1))
                    .frame(height: 200)

                VStack(spacing: 8) {
                    Image(systemName: "hammer.fill")
                        .font(.largeTitle)
                        .foregroundColor(.orange)
                    Text("Animation coming soon...")
                        .font(.headline)
                        .foregroundColor(.accentColor)
                }
            }
            .glassEffect(.clear.interactive(), in: RoundedRectangle(cornerRadius: 34))
            .shadow(color: .white.opacity(0.1), radius: 10)
            .padding()
        }
    }
}

#Preview {
    NavigationStack {
        ErrorDetailView(error: ErrorData.allErrors[0])
            .environmentObject(UserData())
    }
}
