//
//  ProfileComponents.swift
//  DevDen
//
//  Created by Admin on 27/03/26.
//

import SwiftUI

struct ProfileTabSwitcher: View {
    @Binding var selectedTab: String
    private let tabs = ["Contributions", "Performance"]
    
    var body: some View {
        HStack(spacing: 0) {
            ForEach(tabs, id: \.self) { tab in
                Button {
                    withAnimation { selectedTab = tab }
                } label: {
                    Text(tab)
                        .font(.subheadline)
                        .fontWeight(selectedTab == tab ? .semibold : .regular)
                        .foregroundStyle(selectedTab == tab ? .primary : .secondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(
                            selectedTab == tab ? Capsule().fill(Color.secondary.opacity(0.3)) : Capsule().fill(Color.clear)
                        )
                }
            }
        }
        .padding(4)
        .background(Color.secondary.opacity(0.15))
        .clipShape(Capsule())
    }
}

struct ProfileBubbleFilter: View {
    let filters: [String]
    @Binding var selected: String

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(filters, id: \.self) { filter in
                    FilterChip1(title: filter, isSelected: selected == filter) {
                        withAnimation { selected = filter }
                    }
                }
            }
            .padding(.horizontal)
        }
    }
}

struct FilterChip1: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontWeight(isSelected ? .semibold : .regular)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .foregroundStyle(isSelected ? .white : .primary)
                .background(isSelected ? Color.orange : Color.secondary.opacity(0.2))
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Resource Card (Since PostCardView only takes Posts)
struct ResourceProfileCard: View {
    let resource: Resource
    @Environment(DataStore.self) private var dataStore
    
    var user: User? { dataStore.user(for: resource.createdBy) }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Image(systemName: "folder.fill")
                        .foregroundStyle(.orange)
                    Text(user?.username ?? "Unknown")
                        .font(.subheadline)
                        .foregroundStyle(.primary)
                    Text("Resource")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                
                Text(resource.title)
                    .font(.title3.bold())
                    .foregroundStyle(.primary)
                
                Text(resource.overViewDescription ?? resource.description)
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
            
            // Simulated Action Row for Resources
            HStack(spacing: 16) {
                Label(resource.upvotes.formattedCount, systemImage: "arrowshape.up")
                    .foregroundStyle(.orange)
                Label(resource.comments.formattedCount, systemImage: "message")
                    .foregroundStyle(.secondary)
                Spacer()
                Label(resource.shares.formattedCount, systemImage: "arrowshape.turn.up.right")
                    .foregroundStyle(.secondary)
            }
            .font(.caption)
            .padding(.top, 4)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        // Mimicking the background style from PostCardView
        .background(.background.secondary.opacity(0.7))
        .clipShape(RoundedRectangle(cornerRadius: 34, style: .continuous))
    }
}

// MARK: - Stats & Fitness
struct StatsSummaryRow: View {
    @Environment(DataStore.self) private var dataStore
    
    private var postsMade: Int { dataStore.posts.filter { $0.authorId == dataStore.currentUser.id }.count }
    private var resourcesShared: Int { dataStore.resources.filter { $0.createdBy == dataStore.currentUser.id }.count }
    private var canvasHours: Int { 180 } // Can be dynamic
    
    var body: some View {
        HStack(spacing: 0) {
            StatItemView(icon: "clock.fill", value: "\(canvasHours)", title: "hours in canvas", color: .orange)
            Divider().background(Color.gray.opacity(0.5))
            StatItemView(icon: "doc.plaintext.fill", value: "\(resourcesShared)", title: "Resource Shares", color: .orange)
            Divider().background(Color.gray.opacity(0.5))
            StatItemView(icon: "tray.full.fill", value: "\(postsMade)", title: "Posts Made", color: .orange)
        }
        .padding(.vertical, 12)
        .background(.background.secondary.opacity(0.7))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .padding(.horizontal)
    }
}

struct FitnessSquareCard: View {
    let title: String
    let value: String
    let icon: String
    let accentColor: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            
            Spacer()
            
            HStack(alignment: .bottom) {
                Image(systemName: icon)
                    .foregroundStyle(accentColor)
                    .font(.title3)
                Text(value)
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundStyle(.primary)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(.background.secondary.opacity(0.7))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

struct StatItemView: View {
    let icon: String
    let value: String
    let title: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .foregroundStyle(color)
                    .font(.caption)
                Text(value)
                    .font(.headline)
                    .foregroundStyle(.primary)
            }
            Text(title)
                .font(.caption2)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }
}
