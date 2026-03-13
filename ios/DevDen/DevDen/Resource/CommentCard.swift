//
//  CommentCard.swift
//  DevDen
//
//  Created by Manisha on 08/03/26.
//

import SwiftUI

struct CommentCard: View {
    
    let comments = [
        Comment(name: "Priyanshu", text: "Efforts finally paid off.", level: 0, avatar: "avatar"),
        Comment(name: "Kartik", text: "So done with this", level: 1, avatar: "avatar"),
        Comment(name: "Pratik", text: "Is the result out?", level: 2, avatar: "avatar"),
        Comment(name: "Pratik", text: "Is the result out?", level: 1, avatar: "avatar")
//        Comment(id: UUID(), postId: "1", authorId: "1", content: "asdfghj", likes: 50, createdAt: Date())
    ]
    
    var body: some View {
        
        VStack(alignment: .leading, spacing: 28) {
            
            ForEach(comments) { comment in
                
                CommentRow(
                    name: comment.name,
                    text: comment.text,
                    level: comment.level,
                    avatar: comment.avatar
                )
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 28)
                .fill(Color.white.opacity(0.05))
        )
    }
}
