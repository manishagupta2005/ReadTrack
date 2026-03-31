//
//  PostCards.swift
//  DevDen
//
//  Created by Admin on 16/02/26.
//

import SwiftUI

struct PostCardView: View {
    let post: PostModel
    var onTap: () -> Void
    @Environment(DataStore.self) private var dataStore

    var user: User? { dataStore.user(for: post.authorId) }

    var body: some View {
            if let mediaURL = post.mediaURL, let url = URL(string: mediaURL) {
                Button(action: onTap) {
                    VStack(alignment: .leading, spacing: 0) {
                        
                        Color.clear
                            .frame(maxWidth: .infinity)
                            .frame(height: 220)
                            .overlay {
                                AsyncImage(url: url) { phase in
                                    switch phase {
                                    case .success(let image):
                                        image
                                            .resizable()
                                            .scaledToFill()
                                    case .failure:
                                        Image(systemName: "photo")
                                            .foregroundStyle(.secondary)
                                    case .empty:
                                        ProgressView()
                                    @unknown default:
                                        EmptyView()
                                    }
                                }
                            }
                            .clipped()

                        VStack(alignment: .leading, spacing: 8) {
                            HStack(spacing: 6) {
                                Image(systemName: "person.circle")
                                    .foregroundStyle(.orange)
                                Text(user?.username ?? "Unknown")
                                    .font(.subheadline)
                                    .foregroundStyle(.primary)
                                Text(post.createdAt.timeAgoDisplay)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            
                            Text(post.title)
                                .font(.title3.bold())
                                .foregroundStyle(.primary)
                                .lineLimit(2)
                                .multilineTextAlignment(.leading)

//                            HStack(spacing: 6) {
//                                Image(systemName: "person.circle")
//                                    .foregroundStyle(.orange)
//                                Text(user?.username ?? "Unknown")
//                                    .font(.subheadline)
//                                    .foregroundStyle(.primary)
//                                Text(post.createdAt.timeAgoDisplay)
//                                    .font(.caption)
//                                    .foregroundStyle(.secondary)
//                            }

                            Text(post.description)
                                .font(.body)
                                .foregroundStyle(.secondary)
                                .lineLimit(2)
                                .multilineTextAlignment(.leading)

                            ActionButtonsRow(post: post, onCommentTap: onTap)
                                .padding(.top, 4)
                        }
                        .padding(16)
                    }
                }
                .buttonStyle(.plain)
                .glassEffect(
                    .regular.interactive(),
                    in: RoundedRectangle(cornerRadius: 34, style: .continuous)
                )
                .clipShape(RoundedRectangle(cornerRadius: 34, style: .continuous))
                
            } else {
            VStack(alignment: .leading, spacing: 12) {
                Button(action: onTap) {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 6) {
                            Image(systemName: "person.circle")
                                .foregroundStyle(.orange)
                            Text(user?.username ?? "Unknown")
                                .font(.subheadline)
                                .foregroundStyle(.primary)
                            Text(post.createdAt.timeAgoDisplay)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        
                        Text(post.title)
                            .font(.title3)
                            .fontWeight(.bold)
                            .lineLimit(2)
                            .multilineTextAlignment(.leading)
                            .foregroundStyle(.primary)

                        Text(post.description)
                            .font(.body)
                            .lineLimit(4)
                            .multilineTextAlignment(.leading)
                            .foregroundStyle(.primary)
                        
                    }
                }
                .buttonStyle(.plain)

                ActionButtonsRow(post: post, onCommentTap: onTap)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .glassEffect(
                .regular.interactive(),
                in: RoundedRectangle(cornerRadius: 34, style: .continuous)
            )
        }
    }
}

struct RecommendationCardView: View {
    let rec: RecommendationModel

    var body: some View {
        HStack(alignment: .top, spacing: 15) {
            Image(systemName: "photo.fill")
                .resizable()
                .scaledToFill()
                .frame(width: 40, height: 40)
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(rec.title)
                        .font(.headline)
                        .fontWeight(.bold)
                        .lineLimit(1)

                    Spacer()

                    Button {
                    
                    } label: {
                        Text("Join")
                            .foregroundStyle(.orange)
                            
                    }
                    .buttonStyle(.plain)
                }

                Text(rec.subtitle)
                    .font(.caption)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
            }
        }
        .padding()
        .frame(width: 280, height: 90)
        .glassEffect(.regular.interactive(), in: RoundedRectangle(cornerRadius: 34))
        .clipShape(RoundedRectangle(cornerRadius: 34))
    }
}
