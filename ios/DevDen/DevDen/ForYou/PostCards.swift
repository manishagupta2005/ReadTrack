//
//  PostCards.swift
//  DevDen
//
//  Created by Admin on 16/02/26.
//

import SwiftUI

struct ImagePostCardView: View {
    let post: PostModel
    @Environment(DataStore.self) private var dataStore

    var user: User? { dataStore.user(for: post.authorId) }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                Image("Image 1")
                    .resizable()
                    .scaledToFill()
                    .frame(width: 80, height: 80)
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                VStack(alignment: .leading, spacing: 4) {
                    Text(post.title)
                        .font(.headline)
                        .foregroundStyle(.primary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)

                    HStack {
                        Image(systemName: "person.circle")
                            .foregroundStyle(.orange)
                            .font(.body)
                        Text(user?.username ?? "Unknown")
                            .font(.caption)
                            .foregroundStyle(.orange)
                        Text(post.createdAt.timeAgoDisplay).font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Text(post.description)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }
            }
            ActionButtonsRow(post: post)
        }
        .padding()
        .glassEffect(
            .regular.interactive(),
            in: RoundedRectangle(cornerRadius: 34, style: .continuous)
        )
    }
}

struct TextPostCardView: View {
    let post: PostModel
    @Environment(DataStore.self) private var dataStore

    var user: User? { dataStore.user(for: post.authorId) }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text(post.title)
                    .font(.headline)
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

                HStack {
                    Image(systemName: "person.circle")
                        .foregroundStyle(.orange)
                        .font(.body)
                    Text(user?.username ?? "Unknown").font(.caption)
                        .foregroundStyle(.orange)
                    Text(post.createdAt.timeAgoDisplay).font(.caption)
                        .foregroundStyle(.secondary)
                }

                Text(post.description)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .lineLimit(4)
                    .multilineTextAlignment(.leading)
            }
            ActionButtonsRow(post: post)
        }
        .padding()
        .glassEffect(
            .regular.interactive(),
            in: RoundedRectangle(cornerRadius: 34, style: .continuous)
        )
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
                        .foregroundStyle(.primary)
                        .lineLimit(1)

                    Spacer()

                    Text("Join")
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundStyle(.orange)
                }

                Text(rec.subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
            }
        }
        .padding()
        .frame(width: 280, height: 90)
        .glassEffect(
            .regular.interactive(),
            in: RoundedRectangle(cornerRadius: 34)
        )
    }
}
