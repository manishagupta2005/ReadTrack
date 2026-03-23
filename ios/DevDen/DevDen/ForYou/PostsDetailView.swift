//
//  PostsDetailView.swift
//  DevDen
//
//  Created by Admin on 16/02/26.
//

import SwiftUI

// Structs disabled as 'Comment' is commented out in DataModel.swift
/*
struct CommentNode: Identifiable {
    let comment: Comment
    var replies: [CommentNode]
    var id: UUID { comment.id }
}
*/

struct PostDetailView: View {
    let post: PostModel
    @Environment(\.dismiss) private var dismiss
    @Environment(DataStore.self) private var dataStore
    
    @State private var replyingToId: UUID? = nil
    @State private var inputText: String = ""
    @FocusState private var isInputFocused: Bool
    
    var user: User? { dataStore.user(for: post.authorId) }
    
    /*
    var commentTree: [CommentNode] { ... }
    */
    
    var body: some View {
        ZStack(alignment: .bottom) {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
//                        if let avatar = user?.avatarURL {
                            Image(systemName: "photo.fill")
                                .resizable()
                                .scaledToFill()
                                .frame(width: 30, height: 30)
                                .clipShape(Circle())
//                        }
                        Text(user?.username ?? "Unknown")
                            .font(.headline)
                            .foregroundStyle(.primary)
                        Spacer()
                    }
                    .padding(.horizontal)
                    
//                    if let mediaURL = post.mediaURL {
                        Image("Image 1")
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .cornerRadius(15)
//                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text(post.title)
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundStyle(.primary)
                        
                        Text(post.description)
                            .font(.body)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.horizontal)
                    
                    ActionButtonsRow(post: post)
                        .padding(.horizontal)
                    
                    Divider()
                    
                    Text("Comments")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundStyle(.primary)
                        .padding(.horizontal)
                    
                    // Disabled Comment Tree Display
//                    LazyVStack(alignment: .leading, spacing: 0) {
//                        ForEach(commentTree) { node in
//                            CommentTreeView(node: node, replyingToId: $replyingToId, isFocused: $isInputFocused)
//                        }
//                    }
//                    .padding(.horizontal)
//                    .padding(.bottom, 60)
                }
                .padding(.top)
            }
            
            if replyingToId != nil {
                VStack(spacing: 0) {
                    Divider()
                    HStack {
                        TextField("Add a reply...", text: $inputText)
                            .padding(10)
                            .background(.regularMaterial, in: Capsule())
                            .foregroundStyle(.primary)
                            .focused($isInputFocused)
                        
                        Button {
                            inputText = ""
                            replyingToId = nil
                            isInputFocused = false
                        } label: {
                            Text("Post")
                                .fontWeight(.bold)
                                .foregroundStyle(inputText.isEmpty ? .gray : .orange)
                        }
                        .disabled(inputText.isEmpty)
                    }
                    .padding()
                }
            }
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button { dismiss() } label: {
                    Image(systemName: "ellipsis")
                        .fontWeight(.bold)
                }
            }
        }
        .onAppear {
            replyingToId = nil
            inputText = ""
        }
    }
}

// Disabled Comment Views
/*
struct CommentTreeView: View { ... }
struct CommentRowView: View { ... }
*/
