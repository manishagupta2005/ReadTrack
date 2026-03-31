//
//  ForYouView.swift
//  DevDen
//
//  Created by Admin on 11/02/26.
//

import SwiftUI

struct ForYouPostView: View {
    @Environment(DataStore.self) private var dataStore
    @State private var showCreatePost = false
    @State private var selectedPost: PostModel? = nil

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 20) {
                    ForEach(dataStore.posts.prefix(3)) { post in
                        PostCardView(post: post, onTap: {
                            selectedPost = post
                        })
                    }
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Recommendations")
                            .font(.headline)
                            .foregroundStyle(.secondary)
                            .padding(.horizontal)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(dataStore.recommendations) { rec in
                                    RecommendationCardView(rec: rec)
                                }
                            }
                            .buttonStyle(.plain)
                            .padding(.horizontal)
                        }
                    }

                    ForEach(dataStore.posts.dropFirst(3)) { post in
                        PostCardView(post: post, onTap: { selectedPost = post })
                    }
                }
                .padding(.horizontal)
            }
            .navigationTitle("For You")
            .navigationDestination(item: $selectedPost) { post in
                PostDetailView(post: post)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showCreatePost = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showCreatePost = true
                    } label: {
                        Image("Image")
                            .resizable()
                            .scaledToFill()
                            .frame(width: 32, height: 32)
                            .clipShape(.circle)
                            .overlay(Circle().stroke(Color.primary.opacity(0.1), lineWidth: 1))
                    }
                }
            }
            .sheet(isPresented: $showCreatePost) {
                NavigationStack {
                    CreatePostView()
                }
            }
        }
    }
}
#Preview {
    ForYouPostView()
        .environment(DataStore())
}
