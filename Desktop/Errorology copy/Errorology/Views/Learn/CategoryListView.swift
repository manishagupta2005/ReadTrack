import SwiftUI

struct CategoryListView: View {
    let categories: [ErrorCategory] = [.compileTime, .runTime, .logicalSystem]
    @EnvironmentObject var userData: UserData
    @State private var showFactSheet: Bool = false
    @State private var showInsightSheet: Bool = false
    

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                // 4. Daily Challenge
                Button {
                    showFactSheet = true
                } label: {
                    DailyFactCard(fact: FactData.dailyFact, streak: userData.dailyStreak)
                }
                .buttonStyle(PlainButtonStyle())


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
                        let categoryErrors = ErrorData.allErrors.filter { $0.category == category }
                        let completed = categoryErrors.filter { userData.unlockedBadges.contains($0.id) }.count
                        let total = categoryErrors.count
                        
                        NavigationLink(value: category) {
                            CategoryRowView(
                                category: category,
                                completed: completed,
                                total: total
                            )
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
                }

                // MARK: - Today's Insight Section
                VStack(alignment: .leading, spacing: 12) {
                    Text("Today's Insight")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.primary)
                        .textCase(.uppercase)
                        .padding(.leading, 24)
                    
                    TodayInsightCard(insight: InsightData.dailyInsight)
                        .onTapGesture {
                            showInsightSheet = true
                        }
                }
            }
            .padding(.vertical, 20)
            .padding(.horizontal, 16)
            .padding(.bottom, 60)
        }
        .background(PremiumBackground())
        .navigationDestination(for: ErrorCategory.self) { category in
            ErrorListView(category: category)
        }
        .sheet(isPresented: $showFactSheet) {
            FactExplanationSheet(fact: FactData.dailyFact) {
                userData.recordDailyQuizSolved()
                showFactSheet = false
            }
        }
        .sheet(isPresented: $showInsightSheet) {
            InsightDetailSheet(insight: InsightData.dailyInsight)
        }
    }
}


// MARK: - Category Row View
struct CategoryRowView: View {
    let category: ErrorCategory
    let completed: Int
    let total: Int
    
    var skillLevel: String {
        switch category {
        case .compileTime: return "Basics"
        case .runTime: return "Intermediate"
        case .logicalSystem: return "Advanced"
        }
    }
    
    var percent: Double { total == 0 ? 0 : Double(completed) / Double(total) }
    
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
            
            Spacer(minLength: 0)
            
            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(.orange)
        }
        .padding(.vertical, 20)
        .padding(.horizontal, 24)
        .contentShape(Rectangle())
    }
}

// MARK: - Daily Fact Card
struct DailyFactCard: View {
    let fact: CodingFact
    let streak: Int
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Color.orange.opacity(0.15))
                Image(systemName: "questionmark.circle.fill")
                    .font(.system(size: 27))
                    .foregroundColor(.orange)
                   // .shadow(color: .orange, radius: 5)
            }
            .frame(width: 50, height: 50)
            
            VStack(alignment: .leading, spacing: 6) {
                Text("Daily Challenge")
                    .font(.caption.weight(.bold))
                    .foregroundColor(.orange)
                
                Text("Tap to solve!")
                    .font(.system(size: 13, weight: .semibold))
                    
                    .foregroundColor(.white.opacity(0.9))
                    .fixedSize(horizontal: false, vertical: true)
            }
            
            Spacer()
            
            if streak > 0 {
                HStack(spacing: 4) {
                    Text("🔥")
                        .font(.system(size: 16))
                    Text("\(streak)")
                        .font(.headline.weight(.bold))
                        .foregroundColor(.white)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                //.background(Color.white.opacity(0.1))
                .clipShape(Capsule())
            } else {
                Image(systemName: "flame.fill")
                    .font(.system(size: 24))
                    .foregroundColor(.orange)
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white.opacity(0.05))
        )
        .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 4)
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .contentShape(Rectangle())
    }
}

// MARK: - Today's Insight Card
struct TodayInsightCard: View {
    let insight: DailyInsight
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Text("💡")
                    .font(.title3)
                Text("Did you know?")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.orange)
            }
            
            Text(insight.content)
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(.white.opacity(0.9))
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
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
        CategoryListView()
            .environmentObject(UserData())
    }
}
