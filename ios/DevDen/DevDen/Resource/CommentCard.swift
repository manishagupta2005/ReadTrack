//
//  CommentCard.swift
//  DevDen
//
//  Created by Manisha on 08/03/26.
//

//import SwiftUI
//
//struct CommentCard: View {
//
//    @Environment(DataStore.self) private var store
//    let postId: UUID
//
//    var comments: [Comment] {
//        store.comments.filter { $0.postId == postId }
//    }
//
//    var body: some View {
//
//        VStack(alignment: .leading, spacing: 20) {
//
//            if comments.isEmpty {
//                Text("No comments yet")
//                    .foregroundStyle(.secondary)
//            }
//
//            ForEach(comments) { comment in
//                CommentRow(comment: comment)
//                    .padding(.leading, comment.parentCommentId == nil ? 0 : 40)
//            }
//        }
//        .padding(22)
//        .background(
//            RoundedRectangle(cornerRadius: 28)
//                .fill(Color.white.opacity(0.05))
//        )
//    }
//}
//
//#Preview {
//    NavigationStack {
//        CommentCard(postId: UUID())
//            .environment(DataStore())
//            .padding()
//    }
//}
