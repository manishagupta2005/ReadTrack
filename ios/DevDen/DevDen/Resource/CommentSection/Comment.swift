//
//  Comment.swift
//  DevDen
//
//  Created by Manisha on 08/03/26.
//

import SwiftUI

struct CommentCard: View {
    
    let comments: [Comment] = [
        
        Comment(
            id: UUID(),
            postId: "1",
            authorId: "Priyanshu",
            parentCommentId: nil,
            content: "Efforts finally paid off.",
            likes: 23,
            createdAt: Date(),
            updatedAt: nil
        ),
        
        Comment(
            id: UUID(),
            postId: "1",
            authorId: "Kartik",
            parentCommentId: "1",
            content: "So done with this",
            likes: 120,
            createdAt: Date(),
            updatedAt: nil
        ),
        
        Comment(
            id: UUID(),
            postId: "1",
            authorId: "Pratik",
            parentCommentId: "1",
            content: "Is the result out?",
            likes: 98,
            createdAt: Date(),
            updatedAt: nil
        ),
        Comment(
            id: UUID(),
            postId: "2",
            authorId: "Pratik",
            parentCommentId: "2",
            content: "Is the result out?",
            likes: 98,
            createdAt: Date(),
            updatedAt: nil
        )
    ]
    
    var body: some View {
        
        VStack(alignment: .leading, spacing: 20) {
            
            ForEach(comments) { comment in
                
                CommentRow(comment: comment)
                    .padding(.leading, comment.parentCommentId == nil ? 0 : 40)
            }
        }
        .padding(22)
        .background(
            RoundedRectangle(cornerRadius: 28)
                .fill(Color.white.opacity(0.05))
        )
    }
}

struct CommentRow: View {
    
    var comment: Comment
    
    var body: some View {
        
        HStack(alignment: .top, spacing: 12) {
            
            Image(systemName: "person.circle.fill")
                .font(.system(size: 25))
                .foregroundColor(.secondary)
            
            VStack(alignment: .leading, spacing: 6) {
                
                HStack(spacing: 4) {
                    
                    Text(comment.authorId)
                        .fontWeight(.semibold)
                    
                    Text(comment.content)
                }
                .font(.system(size: 15))
                .foregroundColor(.white)
                
                
                HStack(spacing: 12) {
                    
                    Text("2h")
                        .font(.caption)
                        .foregroundColor(.gray)
                    
                    Text("Reply")
                        .font(.caption)
                        .foregroundColor(.gray)
                    
                    
                }
            }
            
            Spacer()
            

            StatButton(
                icon: "arrowshape.up.fill",
                value: "\(comment.likes)"
            )
        }
    }
}

#Preview {
    
    ZStack {
        Color.black.ignoresSafeArea()
        
        CommentCard()
            .padding()
    }
}
