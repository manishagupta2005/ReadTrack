//
//  SharedComponents.swift
//  DevDen
//
//  Created by Admin on 16/02/26.
//

import SwiftUI

struct ActionButtonsRow: View {
    let post: PostModel
    var onCommentTap: (() -> Void)? = nil

    @Environment(DataStore.self) private var dataStore
    @State private var isLiked: Bool = false

    private var currentPost: PostModel {
        dataStore.posts.first(where: { $0.id == post.id }) ?? post
    }

    private func updatePost(_ mutation: (inout PostModel) -> Void) {
        if let index = dataStore.posts.firstIndex(where: { $0.id == post.id }) {
            mutation(&dataStore.posts[index])
        }
    }

    var body: some View {
        HStack {
            Button {
                isLiked.toggle()
                let liked = isLiked
                updatePost { $0.upvotes += liked ? 1 : -1 }
            } label: {
                Label {
                    Text(currentPost.upvotes.formattedCount)
                } icon: {
                    Image(systemName: isLiked ? "arrowshape.up.fill" : "arrowshape.up")
                        .foregroundStyle(.orange)
                }
                .padding(.vertical, 8)
                .padding(.horizontal, 12)
            }
            .buttonStyle(.plain)

            Button {
                onCommentTap?()
            } label: {
                Label {
                    Text(currentPost.commentsCount.formattedCount)
                        .foregroundStyle(.primary)
                } icon: {
                    Image(systemName: "message")
                        .foregroundStyle(.orange)
                }
                .padding(.vertical, 8)
                .padding(.horizontal, 12)
            }
            .buttonStyle(.plain)

            ShareLink(
                item: URL(string: "https://devden.app/post/\(currentPost.id)")!,
                subject: Text(currentPost.title),
                message: Text(currentPost.description),
                preview: SharePreview(
                    currentPost.title,
                    image: Image(currentPost.mediaURL ?? "AppIcon")
                )
            ) {
                Label {
                    Text(currentPost.shares.formattedCount)
                        .foregroundStyle(.primary)
                } icon: {
                    Image(systemName: "arrowshape.turn.up.right")
                        .foregroundStyle(.orange)
                }
                .padding(.vertical, 8)
                .padding(.horizontal, 12)
            }
            .simultaneousGesture(TapGesture().onEnded {
                updatePost { $0.shares += 1 }
            })
            .buttonStyle(.plain)
        }
    }
}

// Formatters for strict DataModels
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
