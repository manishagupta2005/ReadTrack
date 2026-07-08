import SwiftUI

struct InsightDetailSheet: View {
    @Environment(\.dismiss) var dismiss
    let insight: DailyInsight
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 32) {
                    // Header Icon
                    ZStack {
                        Circle()
                            .fill(Color.orange.opacity(0.1))
                            .frame(width: 100, height: 100)
                        
                        Text("💡")
                            .font(.system(size: 50))
                    }
                    .padding(.top, 40)
                    
                    // Content
                    VStack(alignment: .leading, spacing: 20) {
                        Text(insight.title)
                            .font(.title2.weight(.bold))
                            .foregroundColor(.orange)
                        
                        Text(insight.content)
                            .font(.headline)
                            .foregroundColor(.white)
                            .lineSpacing(4)
                        
                        Divider()
                            .overlay(Color.white.opacity(0.1))
                        
                        Text(insight.detailedExplanation)
                            .font(.body)
                            .foregroundColor(.white.opacity(0.8))
                            .lineSpacing(6)
                    }
                    .padding(32)
                    .background(
                        RoundedRectangle(cornerRadius: 32)
                            .fill(Color.white.opacity(0.05))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 32)
                            .stroke(Color.white.opacity(0.1), lineWidth: 1)
                    )
                    .padding(.horizontal, 20)
                }
                .padding(.bottom, 40)
            }
            .background(Color(.systemGroupedBackground).ignoresSafeArea())
            .navigationTitle("Today's Insight")
            .navigationBarTitleDisplayMode(.inline)
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }
}
