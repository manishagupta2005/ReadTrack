//
//  ForYouView.swift
//  DevDen
//
//  Created by Admin on 11/02/26.
//


import SwiftUI

struct CommunityFeedView: View {
    @Environment(DataStore.self) private var dataStore
    @State private var showCreatePost: Bool = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    
                    Text("Trending")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal)
                        .padding(.top, 10)
                    
                    // Trending List
                    LazyVStack(spacing: 16) {
                        ForEach(dataStore.trendingPosts) { post in
                            NavigationLink(destination: PostDetailView(post: post)) {
                                if post.mediaURL != nil {
                                    ImagePostCardView(post: post)
                                } else {
                                    TextPostCardView(post: post)
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal)
                    
                    
                    // Recommendations Horizontal Scroll
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Recommendations")
                            .font(.headline)
                            .foregroundStyle(.secondary)

                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 15) {
                                ForEach(dataStore.recommendations) { rec in
                                    RecommendationCardView(rec: rec)
                                }
                            }
                            .buttonStyle(.plain)
                            .padding(.horizontal)
                        }
                    }
                    Spacer()
                    
                    // Other Posts (Not Trending)
                    LazyVStack(spacing: 16) {
                        ForEach(dataStore.posts.filter { !$0.isTrending }) { post in
                            NavigationLink(destination: PostDetailView(post: post)) {
                                if post.mediaURL != nil {
                                    ImagePostCardView(post: post)
                                } else {
                                    TextPostCardView(post: post)
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .navigationTitle("For You")
//            .navigationSubtitle("Trending")

            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    HStack(spacing: 16) {
                        Button {
                            showCreatePost = true
                        } label: {
                            Image(systemName: "plus")
                                .foregroundStyle(.orange)
                                .font(.title2)
                        }
                        Image("Image")
                            .resizable()
                            .scaledToFill()
                            .frame(width: 32, height: 32)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(Color.primary.opacity(0.1), lineWidth: 1))
                    }
                }
            }
            .sheet(isPresented: $showCreatePost) {
                NavigationStack{
                    CreatePostView()
                }
            }
        }
    }
}

#Preview {
    CommunityFeedView()
        .environment(DataStore())
}
