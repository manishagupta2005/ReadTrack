//
//  ForYouView.swift
//  DevDen
//
//  Created by Admin on 11/02/26.
//


import SwiftUI

// MARK: - 1. Data Models
struct Post: Identifiable {
    let id = UUID()
    let imageName: String?
    let title: String
    let author: String
    let timeAgo: String
    let description: String
    let upvotes: String
    let comments: String
    let shares: String
    let isTrending: Bool
}

struct Recommendation: Identifiable {
    let id = UUID()
    let imageName: String
    let title: String
    let subtitle: String
}

class DataService {
    static let shared = DataService()

    let posts: [Post] = [
        Post(imageName: "Image 1", title: "ICPC Result", author: "ICPC official", timeAgo: "2 hours ago", description: "The final winners of internationally reknown ICPC are announced.", upvotes: "2.3K", comments: "173", shares: "1.1K", isTrending: true),
        Post(imageName: "Image 2", title: "ICPC Result", author: "ICPC official", timeAgo: "5 hours ago", description: "The final winners of internationally reknown ICPC are announced.", upvotes: "2.3K", comments: "173", shares: "1.1K", isTrending: true),
        Post(imageName: nil, title: "CodeForces round 1036(Div 3)", author: "CodeForces", timeAgo: "4 minutes ago", description: "I hope you all are enjoying well, I am excited to inform you all that that edetoria ...Read More", upvotes: "2.3K", comments: "173", shares: "1.1K", isTrending: true),
        Post(imageName: "Image 3", title: "valid parentheses", author: "LeetCode", timeAgo: "4 hours ago", description: "Here's how a stack can help determine if parentheses are balanced. Read More", upvotes: "2.3K", comments: "173", shares: "1.1K", isTrending: false)
    ]
    
    let recommendations: [Recommendation] = [
        Recommendation(imageName: "Cat", title: "DP squad", subtitle: "Be part of DP Squad and level up with fellow creators"),
        Recommendation(imageName: "Cat 2", title: "Apple prep", subtitle: "Explore Apple prep – a community built for collaboration")
    ]
}

struct CommunityFeedView: View {
    @State private var selectedCategory: String = "For you"
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        HStack {
                            Text("For You")
                                .font(.system(size: 34, weight: .bold))
                                .foregroundColor(.white)
                            Spacer()
                            Image(systemName: "plus")
                                .foregroundColor(.orange)
                                .font(.title2)
                            Image("Image")
                                .resizable()
                                .scaledToFill()
                                .frame(width: 40, height: 40)
                                .clipShape(Circle())
                        }
                        .padding(.horizontal)
                        
                        Text("Trending")
                            .font(.headline)
                            .foregroundColor(.gray)
                            .padding(.horizontal)
                        
                        LazyVStack(spacing: 16) {
                            ForEach(DataService.shared.posts.filter { $0.isTrending }) { post in
                                NavigationLink(destination: PostDetailView(post: post)) {
                                    if post.imageName != nil {
                                        ImagePostCardView(post: post)
                                    } else {
                                        TextPostCardView(post: post)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal)
                        
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Recommendations")
                                .font(.headline)
                                .foregroundColor(.gray)
                                .padding(.horizontal)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 15) {
                                    ForEach(DataService.shared.recommendations) { rec in
                                        RecommendationCardView(rec: rec)
                                    }
                                }
                                .padding(.horizontal)
                            }
                        }
                        .padding(.vertical, 10)

                        LazyVStack(spacing: 16) {
                            ForEach(DataService.shared.posts.filter { !$0.isTrending }) { post in
                                NavigationLink(destination: PostDetailView(post: post)) {
                                    if post.imageName != nil {
                                        ImagePostCardView(post: post)
                                    } else {
                                        TextPostCardView(post: post)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 20)
                    }
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}


struct RecommendationCardView: View {
    let rec: Recommendation
    
    var body: some View {
        HStack(alignment: .top, spacing: 15) {
            Image(rec.imageName)
                .resizable()
                .scaledToFill()
                .frame(width: 50, height: 50)
                .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(rec.title)
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    Spacer()
                    Text("Join")
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundColor(.orange)
                }
                
                Text(rec.subtitle)
                    .font(.caption)
                    .foregroundColor(.gray.opacity(0.9))
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding()
        .frame(width: 280)
        .modifier(LiquidGlassCardModifier())
    }
}

struct ImagePostCardView: View {
    let post: Post
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                if let imgName = post.imageName {
                    Image(imgName)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 80, height: 80) 
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(post.title)
                        .font(.headline)
                        .foregroundColor(.white)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                    
                    HStack {
                        Image(systemName: "person.circle.fill")
                            .foregroundColor(.orange)
                            .font(.caption)
                        Text(post.author)
                            .font(.caption)
                            .foregroundColor(.orange)
                        Text(post.timeAgo)
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    Text(post.description)
                        .font(.footnote)
                        .foregroundColor(.gray.opacity(0.8))
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                        .padding(.top, 2)
                }
            }
            ActionButtonsRow(post: post)
        }
        .padding()
        .modifier(LiquidGlassCardModifier())
    }
}

struct TextPostCardView: View {
    let post: Post
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text(post.title)
                    .font(.headline)
                    .foregroundColor(.white)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                
                HStack {
                    Image(systemName: "person.circle.fill")
                        .foregroundColor(.orange)
                        .font(.caption)
                    Text(post.author)
                        .font(.caption)
                        .foregroundColor(.orange)
                    Text(post.timeAgo)
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                Text(post.description)
                    .font(.footnote)
                    .foregroundColor(.gray.opacity(0.8))
                    .lineLimit(4)
                    .multilineTextAlignment(.leading)
                    .padding(.top, 4)
            }
            ActionButtonsRow(post: post)
        }
        .padding()
        .modifier(LiquidGlassCardModifier())
    }
}

struct ActionButtonsRow: View {
    let post: Post
    var body: some View {
        HStack {
            ActionButton(icon: "arrow.up", text: post.upvotes, color: .orange)
            Spacer()
            ActionButton(icon: "bubble.left", text: post.comments, color: .white)
            Spacer()
            ActionButton(icon: "arrowshape.turn.up.right", text: post.shares, color: .white)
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
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background(Color.black.opacity(0.5))
        .foregroundColor(color)
        .cornerRadius(20)
    }
}

struct LiquidGlassCardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background {
                Rectangle()
                    .fill(.ultraThinMaterial)
            }
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(
                        LinearGradient(
                            colors: [.white.opacity(0.3), .white.opacity(0.05)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
    }
}

struct PostDetailView: View {
    let post: Post
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            Text(post.title).foregroundColor(.white).font(.title)
        }
    }
}

#Preview {
    CommunityFeedView()
}
