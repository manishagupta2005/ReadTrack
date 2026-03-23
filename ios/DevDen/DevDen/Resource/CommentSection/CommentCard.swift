//
//  CommentCard.swift
//  DevDen
//
//  Created by Manisha on 08/03/26.
//

import SwiftUI

struct CommentCard: View {
    
    @Environment(DataStore.self) private var store
    let resourceId: UUID
    
    var comments: [Comment] {
        store.comments
            .filter { $0.postId == resourceId }
            .sorted { $0.createdAt < $1.createdAt }
    }
    
    var body: some View {
        
        VStack(alignment: .leading, spacing: 16) {
            
            if comments.isEmpty {
                Text("No comments yet")
                    .foregroundStyle(.secondary)
            }
            
            ForEach(comments) { comment in
                CommentRow(comment: comment)
                    .padding(.leading, comment.parentCommentId == nil ? 0 : 24)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 22)
                .fill(.background)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22)
                .stroke(Color(.separator))
        )

    }
}

#Preview("Comment Card") {
    
    let store = DataStore()
    let sampleId = store.comments.first?.postId ?? UUID()
    
    return CommentCard(resourceId: sampleId)
        .environment(store)
        .padding()
}
