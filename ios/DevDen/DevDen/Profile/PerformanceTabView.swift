//
//  PerformanceTabView.swift
//  DevDen
//
//  Created by Admin on 27/03/26.
//

import SwiftUI

struct PlatformRating: Identifiable {
    let id = UUID()
    let platform: String
    let score: Int
    let color: Color
    let icon: String
}

struct PerformanceTabView: View {
    @Environment(DataStore.self) private var dataStore
    
    // Generating dynamic ratings based on User ID hash to make it unique per user
    private var dynamicRatings: [PlatformRating] {
        let baseHash = abs(dataStore.currentUser.id.hashValue)
        return [
            PlatformRating(platform: "CodeForces", score: 1200 + (baseHash % 800), color: .blue, icon: "chart.bar.fill"),
            PlatformRating(platform: "Leetcode", score: 1500 + (baseHash % 700), color: .orange, icon: "chevron.left.forwardslash.chevron.right"),
            PlatformRating(platform: "CodeChef", score: 1400 + (baseHash % 900), color: .brown, icon: "crown.fill"),
            PlatformRating(platform: "GFG", score: 1300 + (baseHash % 600), color: .green, icon: "g.circle.fill")
        ]
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            
            // Fitness Grid
            HStack(spacing: 12) {
                // Awards Card
                VStack {
                    Text("Awards")
                        .font(.headline)
                        .foregroundStyle(.primary)
                    Spacer()
                    HStack(spacing: -12) {
                        Image(systemName: "hexagon.fill").font(.title).foregroundStyle(.cyan)
                        Image(systemName: "seal.fill").font(.largeTitle).foregroundStyle(
                            LinearGradient(colors: [.purple, .blue], startPoint: .topLeading, endPoint: .bottomTrailing)
                        )
                        Image(systemName: "shield.fill").font(.title).foregroundStyle(.green)
                    }
                    Spacer()
                }
                .frame(maxWidth: .infinity)
                .frame(height: 140)
                .background(.background.secondary.opacity(0.7))
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                
                // Stats VStack
                VStack(spacing: 12) {
                    FitnessSquareCard(title: "Problems Solved", value: "630", icon: "chart.bar.xaxis", accentColor: .orange)
                    FitnessSquareCard(title: "Streak", value: "430 days", icon: "flame.fill", accentColor: .orange)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 140)
            }
            .padding(.horizontal)
            
            Text("Ratings")
                .font(.title3)
                .fontWeight(.bold)
                .foregroundStyle(.primary)
                .padding(.horizontal)
            
            // Ratings Grid Row
            HStack(spacing: 12) {
                ForEach(dynamicRatings) { rating in
                    VStack(spacing: 10) {
                        Image(systemName: rating.icon)
                            .font(.title2)
                            .foregroundStyle(rating.color)
                        
                        Text(rating.platform)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                        
                        Text("\(rating.score)")
                            .font(.headline)
                            .foregroundStyle(.primary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(.background.secondary.opacity(0.7))
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
            }
            .padding(.horizontal)
        }
    }
}

#Preview("Performance Tab") {
    ScrollView {
        PerformanceTabView()
            .padding()
    }
    .environment(DataStore())
}
