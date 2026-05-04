import SwiftUI

struct QuizHomeView: View {
    @EnvironmentObject var userData: UserData
    let categories: [ErrorCategory] = [.compileTime, .runTime, .logicalSystem]
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
               
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 16), GridItem(.flexible(), spacing: 16)], spacing: 16) {
                    let nextTopic = ErrorData.allErrors.first { !userData.unlockedBadges.contains($0.id) }
                    let unlockedCount = userData.unlockedBadges.count
                    let totalCount = ErrorData.allErrors.count
                    
                    if let error = nextTopic {
                        NavigationLink(destination: QuizQuestionView(error: error)) {
                            QuizDashboardCard(
                                
                                title: "UP NEXT",
                                subtitle: error.title,
                                accentColor: .orange,
                                showBadge: false
                            )
                        }
                        .buttonStyle(PlainButtonStyle())
                    } else {
                        QuizDashboardCard(
                            title: "STATUS",
                            subtitle: "All Completed!",
                            accentColor: .green,
                            showBadge: false
                        )
                    }
                    
                    // Right Card: Badge Vault
                    NavigationLink(destination: BadgeVaultView()) {
                        QuizDashboardCard(
                            title: "MY BADGES",
                            subtitle: "Badges Unlocked",
                            accentColor: .orange,
                            showBadge: true,
                            progress: Double(unlockedCount) / Double(totalCount),
                            countText: "\(unlockedCount)/\(totalCount)"
                        )
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                .padding(.horizontal)
                
                // MARK: - Categories Section
                VStack(alignment: .leading, spacing: 12) {
                    Text("Topics")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.primary)
                        .textCase(.uppercase)
                        .padding(.leading, 24)
                    
                    VStack(spacing: 0) {
                        ForEach(categories.indices, id: \.self) { index in
                            let category = categories[index]
                            NavigationLink(destination: QuizErrorListView(category: category)) {
                                QuizCategoryItemView(category: category)
                            }
                            .buttonStyle(PlainButtonStyle())
                            
                            if index < categories.count - 1 {
                                Divider()
                                    .overlay(Color.white.opacity(0.1))
                                    .padding(.horizontal, 24)
                            }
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
                    .padding(.horizontal)
                }
            }
            .padding(.vertical, 20)
        }
        .background(PremiumBackground())
    }
}

struct QuizCategoryItemView: View {
    @EnvironmentObject var userData: UserData
    let category: ErrorCategory
    
    var body: some View {
        HStack(spacing: 20) {
            Image(systemName: category.iconName)
                .resizable()
                .scaledToFit()
                .frame(width: 32, height: 32)
                .foregroundColor(.orange)
                .padding(8)

            
            VStack(alignment: .leading, spacing: 4) {
                Text(category.rawValue)
                    .font(.headline)
                    .foregroundColor(.white)
                
                Text(category.description)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(.secondary.opacity(0.3))
        }
        .padding(.vertical, 20)
        .padding(.horizontal, 24)
        .contentShape(Rectangle())
    }
}

struct QuizDashboardCard: View {
    let title: String
    let subtitle: String
    let icon: String?
    let accentColor: Color
    let showBadge: Bool
    let progress: Double?
    let countText: String? // New field for numerical count display
    
    init(title: String, subtitle: String, icon: String? = nil, accentColor: Color, showBadge: Bool, progress: Double? = nil, countText: String? = nil) {
        self.title = title
        self.subtitle = subtitle
        self.icon = icon
        self.accentColor = accentColor
        self.showBadge = showBadge
        self.progress = progress
        self.countText = countText
    }
    
    var body: some View {
        ZStack {
            if title == "MY BADGES", let progress = progress {
                // Style 1: Centered Gauge for Badges
                VStack(spacing: 16) {
                    Text(title)
                        .font(.system(size: 13, weight: .black))
                        .foregroundColor(accentColor.opacity(0.8))
                        .tracking(1.5)
                        .textCase(.uppercase)
                    
                    ZStack {
                        Gauge(value: progress) {
                            EmptyView()
                        }
                        .gaugeStyle(.accessoryCircularCapacity)
                        .tint(accentColor)
                        .scaleEffect(1.05)
                        
                        if let countText = countText {
                            Text(countText)
                                .font(.system(.footnote, design: .rounded).weight(.black))
                                .foregroundColor(.white)
                        }
                    }
                    .frame(width: 50, height: 50)
                    
                    Text(subtitle)
                        .font(.footnote.weight(.medium))
                        .foregroundColor(.secondary)
                        .padding(.top, 4)
                }
            } else {
                // Style 2: Spotlight / Native iOS Style for UP NEXT
                VStack(alignment: .leading, spacing: 0) {
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(title)
                                .font(.caption.weight(.bold))
                                .foregroundColor(accentColor)
                                .textCase(.uppercase)
                                .padding(.bottom, 2)
                            
                            Text(subtitle)
                                .font(.system(size: 19, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                                .lineLimit(2)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        Spacer()
                    }
                    
                    Spacer()
                    
                    HStack(alignment: .bottom) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Resume")
                                .font(.subheadline.weight(.semibold))
                                .foregroundColor(.white.opacity(0.8))
                            Text("Tap to play")
                                .font(.caption2)
                                .foregroundColor(.white.opacity(0.5))
                        }
                        
                        Spacer()
                        
                        Image(systemName: "play.circle.fill")
                            .font(.system(size: 36))
                            .foregroundStyle(accentColor.gradient)
                            .symbolRenderingMode(.hierarchical)
                    }
                }
                .padding(20)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 140)
        .background(
            RoundedRectangle(cornerRadius: 32)
                .fill(Color.white.opacity(0.05))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 32)
                .stroke(Color.white.opacity(0.1), lineWidth: 1)
        )
    }
}

#Preview {
    NavigationStack {
        QuizHomeView()
            .environmentObject(UserData())
    }
}

