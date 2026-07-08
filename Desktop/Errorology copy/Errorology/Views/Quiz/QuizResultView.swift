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
            // Background depending on score
            if score == total {
                PremiumBackground()
            }
            
            // Alert Card
            VStack(spacing: 24) {
                if score == total {
                    perfectScoreContent
                } else {
                    imperfectScoreContent
                }
                
                backButton
            }
            .padding(32)
            .background(
                Group {
                    if score != total {
                        RoundedRectangle(cornerRadius: 32, style: .continuous)
                            .fill(.ultraThinMaterial)
                    }
                }
            )
            .overlay(
                Group {
                    if score != total {
                        RoundedRectangle(cornerRadius: 32, style: .continuous)
                            .stroke(Color.white.opacity(0.2), lineWidth: 1)
                    }
                }
            )
            .shadow(color: score != total ? .black.opacity(0.3) : .clear, radius: 30, x: 0, y: 15)
            .scaleEffect(animateIn ? 1 : 0.8)
            .opacity(animateIn ? 1 : 0)
            .padding(24)
            .frame(maxWidth: 360)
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
    
    private var perfectScoreContent: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(error.badgeStyle.accentColor.opacity(0.4))
                    .frame(width: 180, height: 180)
                    .blur(radius: 40)
                
                BadgeCardView(error: error, isUnlocked: true)
                    .frame(width: 140, height: 170)
                    .rotation3DEffect(
                        .degrees(animateIn ? 0 : 20),
                        axis: (x: 1.0, y: 0.0, z: 0.0)
                    )
            }
            
            VStack(spacing: 8) {
                Text("NEW BADGE UNLOCKED")
                    .font(.caption.bold())
                    .foregroundColor(.orange)
                    .textCase(.uppercase)
                    .tracking(1.5)
                
                Text("Here is your new badge!")
                    .font(.title2.bold())
                    .foregroundColor(.white)
            }
        }
    }
    
    private var imperfectScoreContent: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("You scored \(score)/\(total)")
                .font(.title2.bold())
                .foregroundColor(.white)
            
            Text("Review them and try again.")
                .font(.body)
                .foregroundColor(.white.opacity(0.8))
                .multilineTextAlignment(.leading)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private var backButton: some View {
        Button(action: {
            if score == total {
                onDone?()
            } else {
                dismiss()
            }
        }) {
            Text(score == total ? "Done" : "Try Again")
                .font(.headline.weight(.bold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    Group {
                        if score == total {
                            LinearGradient(
                                colors: [Color.orange, Color.orange.opacity(0.8)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        } else {
                            Color.white.opacity(0.1)
                        }
                    }
                )
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(
                    Group {
                        if score != total {
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(Color.white.opacity(0.2), lineWidth: 1)
                        }
                    }
                )
                .shadow(color: score == total ? Color.orange.opacity(0.3) : .clear, radius: 10, y: 5)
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
