import SwiftUI

struct BadgeVaultView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var userData: UserData
    
    private let columns = [
        GridItem(.flexible(), spacing: 20),
        GridItem(.flexible(), spacing: 20)
    ]
    
    private var allMasteryBadges: [ErrorItem] {
        ErrorCategory.allCases.map { ErrorData.masteryQuiz(for: $0) }
    }
    
    private var totalBadges: Int { ErrorData.allErrors.count + allMasteryBadges.count }
    private var unlockedCount: Int {
        let regularUnlocked = ErrorData.allErrors.filter { userData.unlockedBadges.contains($0.id) }.count
        let masteryUnlocked = allMasteryBadges.filter { userData.unlockedBadges.contains($0.id) }.count
        return regularUnlocked + masteryUnlocked
    }
    private var progressFraction: Double {
        totalBadges > 0 ? Double(unlockedCount) / Double(totalBadges) : 0
    }
    
    // Grouped by category
    private var compileErrors: [ErrorItem]   { ErrorData.allErrors.filter { $0.category == .compileTime } }
    private var runtimeErrors: [ErrorItem]   { ErrorData.allErrors.filter { $0.category == .runTime } }
    private var logicalErrors: [ErrorItem]   { ErrorData.allErrors.filter { $0.category == .logicalSystem } }
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 28) {
                
                // MARK: – Hero header
                heroHeader
                
                // MARK: – Mastery Badges
                categorySection(title: "Mastery Badges", subtitle: "Category Masters", errors: allMasteryBadges)
                
                // MARK: – Category sections
                categorySection(title: "Compile Time Error", subtitle: "Caught before execution", errors: compileErrors)
                categorySection(title: "Runtime Error", subtitle: "Strikes while running", errors: runtimeErrors)
                categorySection(title: "System Error", subtitle: "The sneaky ones", errors: logicalErrors)
                
                Spacer(minLength: 32)
            }
            .padding(.horizontal, 30)
            .padding(.top, 12)
        }
        .background(PremiumBackground())
        .navigationTitle("Badge Vault")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    // MARK: – Hero Header
    private var heroHeader: some View {
        VStack(spacing: 16) {
            // Trophy icon
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color.orange.opacity(0.35), .clear],
                            center: .center,
                            startRadius: 10,
                            endRadius: 52
                        )
                    )
                    .frame(width: 104, height: 104)
                
                Image(systemName: "trophy.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 52, height: 52)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color(hue: 0.12, saturation: 0.9, brightness: 1.0),
                                     Color(hue: 0.08, saturation: 0.85, brightness: 0.75)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .shadow(color: .orange.opacity(0.7), radius: 14)
            }
            
            VStack(spacing: 6) {
                Text("\(unlockedCount) of \(totalBadges) Unlocked")
                    .font(.system(size: 22, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                
                Text(progressTagline)
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.55))
            }
            
            // Progress bar
            VStack(alignment: .leading, spacing: 6) {
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.white.opacity(0.08))
                            .frame(height: 10)
                        
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [Color(hue: 0.12, saturation: 0.95, brightness: 1.0),
                                             Color(hue: 0.05, saturation: 0.9, brightness: 0.85)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: geo.size.width * progressFraction, height: 10)
                            .animation(.spring(response: 0.8, dampingFraction: 0.7), value: progressFraction)
                    }
                }
                .frame(height: 10)
            }
            .padding(.horizontal, 8)
        }
        .padding(.vertical, 24)
        .padding(.horizontal, 20)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .stroke(Color.white.opacity(0.08), lineWidth: 1)
                )
        )
    }
    
    // MARK: – Category Section
    private func categorySection(title: String, subtitle: String, errors: [ErrorItem]) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            // Section header
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 17, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                Text(subtitle)
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.45))
            }
            .padding(.leading, 2)
            
            // Badge grid
            LazyVGrid(columns: columns, spacing: 20) {
                ForEach(errors) { errorItem in
                    let isUnlocked = userData.unlockedBadges.contains(errorItem.id)
                    BadgeCardView(error: errorItem, isUnlocked: isUnlocked)
                        .aspectRatio(0.95, contentMode: .fill)
                }
            }
        }
    }
    
    private var progressTagline: String {
        switch unlockedCount {
        case 0:          return "Start learning to earn your first badge!"
        case 1...3:      return "You're just getting warmed up 🔥"
        case 4...7:      return "On a roll — keep going! 🚀"
        case 8...10:     return "Almost there, legend! ⚡"
        case totalBadges: return "All badges collected! You're a legend 🏆"
        default:         return "Keep debugging, keep growing!"
        }
    }
}

#Preview {
    NavigationStack {
        BadgeVaultView()
            .environmentObject(UserData())
    }
}
