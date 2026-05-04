import SwiftUI

struct QuizResultView: View {
    @EnvironmentObject var userData: UserData
    @Environment(\.dismiss) var dismiss
    
    let error: ErrorItem
    let score: Int
    let total: Int
    var onDone: (() -> Void)? = nil
    
    @State private var animateIn = false
    
    var body: some View {
        ZStack {
            // Full-screen blurred background
            Rectangle()
                .fill(.black.opacity(0.4))
                .ignoresSafeArea()
                .background(.ultraThinMaterial)
            
            // Celebration Card
            VStack(spacing: 32) {
                badgeSection
                scoreSummary
                backButton
            }
            .padding(40)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 48, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 48, style: .continuous)
                    .stroke(Color.white.opacity(0.2), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.3), radius: 30, x: 0, y: 15)
            .scaleEffect(animateIn ? 1 : 0.8)
            .opacity(animateIn ? 1 : 0)
            .padding(24)
            .frame(maxWidth: 400)
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7, blendDuration: 0)) {
                animateIn = true
            }
            
            let percentage = (score * 100) / total
            DispatchQueue.main.async {
                userData.completeQuiz(for: error, score: percentage)
            }
        }
        .sensoryFeedback(.success, trigger: animateIn)
        .interactiveDismissDisabled()
    }
    
    private var badgeSection: some View {
        VStack(spacing: 24) {
            // Real Badge Display
            ZStack {
                if score == total {
                    // Epic glow behind the winning badge
                    Circle()
                        .fill(error.badgeStyle.accentColor.opacity(0.4))
                        .frame(width: 220, height: 220)
                        .blur(radius: 50)
                }
                
                BadgeCardView(error: error, isUnlocked: score == total)
                    .frame(width: 160, height: 195)
                    .rotation3DEffect(
                        .degrees(animateIn ? 0 : 20),
                        axis: (x: 1.0, y: 0.0, z: 0.0)
                    )
            }
            
            VStack(spacing: 8) {
                Text(score == total ? "HERE IS YOUR BADGE" : "QUIZ COMPLETED")
                    .font(.caption.bold())
                    .foregroundColor(score == total ? .orange : .orange)
                    .textCase(.uppercase)
                    .tracking(1.5)
                
                Text(error.title)
                    .font(.title2.bold())
                    .foregroundColor(.white)
            }
        }
    }
    
    private var scoreSummary: some View {
        VStack(spacing: 12) {
            Text("\(score) / \(total)")
                .font(.system(size: 40, weight: .black, design: .rounded))
                .foregroundColor(.orange)
                .shadow(color: .orange.opacity(0.3), radius: 20)
            
            Text(score == total ? "Perfect Score!" : "Great Effort!")
                .font(.title3.weight(.medium))
                .foregroundColor(.white.opacity(0.8))
            
            if score < total {
                Text("Complete with a perfect score to unlock this badge!")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.6))
                    .multilineTextAlignment(.center)
                    .padding(.top, 4)
            }
        }
    }
    
    private var backButton: some View {
        Button(action: {
            if score == total {
                onDone?()
            } else {
                dismiss()
            }
        }) {
            Text(score == total ? "Done" : "Back to Quiz")
                .font(.headline.weight(.bold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .background(
                    LinearGradient(
                        colors: score == total ? [Color.orange, Color.orange.opacity(0.8)] : [Color(white: 0.25), Color(white: 0.15)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .shadow(color: score == total ? Color.orange.opacity(0.4) : .clear, radius: 15, y: 8)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    QuizResultView(
        error: ErrorData.allErrors[0],
        score: 5,
        total: 6
    )
    .environmentObject(UserData())
}
