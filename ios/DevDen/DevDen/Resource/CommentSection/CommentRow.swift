//
//  CommentRow.swift
//  DevDen
//
//  Created by Manisha on 22/03/26.
//

import SwiftUI

struct CommentRow: View {
    
    @Environment(DataStore.self) private var store
    let comment: Comment
    
    var user: User? {
        store.user(for: comment.authorId)
    }
    
    var body: some View {
        
        VStack(alignment: .leading, spacing: 6) {
         
            
            HStack {
                Text(user?.username ?? "User")
                    
                    .font(.subheadline.bold())
                
                Spacer()
                
                Text(comment.createdAt, style: .relative)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
        
            
            Text(comment.content)
                .font(.subheadline)
            
           
            
            HStack(spacing: 12) {
                
                HStack(spacing: 4) {
                    Image(systemName: "arrowshape.up.fill")
                        .foregroundColor(.accentColor)
                    Text("\(comment.likes)")
                }
                
                Button("Reply") {
                    print("Reply tapped for comment: \(comment.id)")
                }
            }
            .font(.caption)
           // .foregroundStyle(.secondary)
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 22)
                .fill(.background)
        )
//        .overlay(
//            RoundedRectangle(cornerRadius: 22)
//                .stroke(Color(.separator))
//        )
    }
}


#Preview("Comment Row") {
    CommentRow(
        comment: Comment(
            id: UUID(),
            postId: UUID(),
            authorId: UUID(),
            parentCommentId: nil,
            content: "This is a sample comment.",
            likes: 12,
            createdAt: .now,
            updatedAt: nil
        )
    )
    .environment(DataStore())
    .padding()
}
