//
//  PostsDetailView.swift
//  DevDen
//
//  Created by Admin on 16/02/26.
//

import SwiftUI

struct PostDetailView: View {
    let post: PostModel
    @Environment(DataStore.self) private var dataStore

    @State private var inputText: String = ""
    @FocusState private var isInputFocused: Bool
    @State private var showReportAlert = false

    var user: User? { dataStore.user(for: post.authorId) }

    var body: some View {
        ZStack(alignment: .bottom) {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {

                    HStack {
                        if let avatarURL = user?.avatarURL, let url = URL(string: avatarURL) {
                            AsyncImage(url: url) { phase in
                                switch phase {
                                case .success(let image):
                                    image.resizable().scaledToFill()
                                default:
                                    Image(systemName: "person.circle.fill")
                                        .resizable()
                                }
                            }
                            .frame(width: 30, height: 30)
                            .clipShape(Circle())
                        } else {
                            Image(systemName: "person.circle.fill")
                                .resizable()
                                .frame(width: 30, height: 30)
                        }

                        Text(user?.username ?? "Unknown")
                            .font(.headline)

                        Text(post.createdAt.timeAgoDisplay)
                            .font(.subheadline)

                        Spacer()
                    }
                    .padding(.horizontal)

                    if let mediaURL = post.mediaURL, let url = URL(string: mediaURL) {
                        AsyncImage(url: url) { phase in
                            switch phase {
                            case .success(let image):
                                Color.clear
                                    .frame(height:220)
                                    .frame(maxWidth:.infinity)
                                    .overlay{
                                        image
                                            .resizable()
                                            .scaledToFill()
                                    }
                        
                            case .failure:
                                Image(systemName: "photo")
                                    .foregroundStyle(.secondary)
                                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                            case .empty:
                                ProgressView()
                                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                            @unknown default:
                                EmptyView()
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 220)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                        .padding(.horizontal)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text(post.title)
                            .font(.title2)
                            .fontWeight(.bold)

                        Text(post.description)
                            .font(.body)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.horizontal)

                    ActionButtonsRow(post: post)
                        .padding(.horizontal)

                    Divider()

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Comments")
                            .font(.title3)
                            .fontWeight(.bold)
                            .padding(.horizontal)

                        CommentCard(resourceId: post.id)
                    }
                    .padding(.horizontal)

                    Color.clear.frame(height: 80)
                }
                .padding(.top)
            }
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Section {
                        Button(role: .destructive) {
                            showReportAlert = true
                        } label: {
                            Label("Report", systemImage: "exclamationmark.bubble")
                        }
                    }
                } label: {
                    Image(systemName: "ellipsis")
                }
            }
        }
        .alert("Report Post", isPresented: $showReportAlert) {
            Button("Cancel", role: .cancel) {
                
            }
            Button("Report", role: .destructive) {
                
            }
        } message: {
            Text("Are you sure you want to report this post?")
        }
    }
}

#Preview {
    let mockStore = DataStore()
    NavigationStack {
        PostDetailView(post: mockStore.posts[2])
            .environment(mockStore)
    }
}

