//
//  SharedComponents.swift
//  DevDen
//
//  Created by Admin on 16/02/26.
//


import SwiftUI

struct ActionButtonsRow: View {
    let post: PostModel
    @State private var isLiked: Bool = false
    
    var body: some View {
        HStack {
            Button {
                    isLiked.toggle()
            } label: {
                ActionButton(
                    icon: isLiked ? "arrowshape.up.fill" : "arrowshape.up",
                    text: post.upvotes.formattedCount,
                    color: .orange
                )
            }
            .buttonStyle(.plain)
            
            Spacer()
            
            ActionButton(icon: "message", text: post.commentsCount.formattedCount, color: .primary)
            
            Spacer()
            
            ShareLink(
                item: URL(string: "https://devden.app/post/\(post.id)")!,
                subject: Text(post.title),
                message: Text(post.description),
                preview: SharePreview(post.title, image: Image(post.mediaURL ?? "AppIcon"))
            ) {
                ActionButton(icon: "arrowshape.turn.up.right", text: post.shares.formattedCount, color: .primary)
            }
            .buttonStyle(.plain)
        }
    }
}

struct ActionButton: View {
    let icon: String
    let text: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
            if !text.isEmpty { Text(text) }
        }
        .font(.caption)
        .fontWeight(.medium)
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .glassEffect(.regular.interactive(), in: .capsule)
        .foregroundStyle(color)
    }
}


// MARK: - Formatters for strict DataModels
extension Int {
    var formattedCount: String {
        if self >= 1000 {
            return String(format: "%.1fK", Double(self) / 1000.0)
        }
        return "\(self)"
    }
}

extension Date {
    var timeAgoDisplay: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .short
        return formatter.localizedString(for: self, relativeTo: Date())
    }
}
