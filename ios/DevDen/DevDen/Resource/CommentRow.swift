//
//  CommentRow.swift
//  DevDen
//
//  Created by Manisha on 08/03/26.
//

import SwiftUI

struct CommentRow: View {
    
    var name: String
    var text: String
    var level: Int
    var avatar: String
    
    var body: some View {
        
        HStack(alignment: .top, spacing: 12) {
            
            // indentation
            Spacer()
                .frame(width: CGFloat(level) * 28)
            
            
            // Thread line
            if level > 0 {
                VStack(spacing: 0) {
                    
                    Rectangle()
                        .fill(Color.white.opacity(0.25))
                        .frame(width: 1, height: 18)
                    
                    Rectangle()
                        .fill(Color.white.opacity(0.25))
                        .frame(width: 18, height: 1)
                }
            }
            
            
            // Avatar
            Image(avatar)
                .resizable()
                .frame(width: 36, height: 36)
                .clipShape(Circle())
            
            
            VStack(alignment: .leading, spacing: 6) {
                
                // Name + time
                HStack(spacing: 6) {
                    
                    Text(name)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                    
                    Text("2h")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                
                
                // Comment text
                Text(text)
                    .foregroundColor(.white)
                
                
                // Bottom row
                HStack(spacing: 16) {
                    
                    Text("Reply")
                        .foregroundColor(.gray)
                    
                    HStack(spacing: 6) {
                        
                        Image(systemName: "arrowshape.up.fill")
                            .foregroundColor(.orange)
                        
                        Text("2.3K")
                            .foregroundColor(.orange)
                        
                        Image(systemName: "arrowshape.down")
                            .foregroundColor(.gray)
                    }
                    
                    Spacer()
                    
                    Image(systemName: "ellipsis")
                        .foregroundColor(.gray)
                }
                .font(.footnote)
            }
        }
    }
}
