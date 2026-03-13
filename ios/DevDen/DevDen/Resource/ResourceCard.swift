//
//  ResourceCard.swift
//  DevDen
//
//  Created by Manisha on 06/03/26.
//

import SwiftUI

struct ResourceCard: View {
    
    var image: String
    var title: String
    var source: String
    var subtitle: String
    var upvotes: String
    
    var body: some View {
        
        VStack(alignment: .leading, spacing: 18) {
            
            HStack(spacing: 10) {
                
                Image(image)
                    .resizable()
                    .scaledToFill()
//                    .frame(width: 125, height: 125)
                    .clipShape(RoundedRectangle(cornerRadius: 24))
                
                VStack(alignment: .leading, spacing: 6) {
                    
                    Text(title)
                        .font(.title3)
                        .fontWeight(.bold)
                        .lineLimit(2)
                    
                    Text("(\(source))")
                        .font(.title3)
                        .fontWeight(.bold)
                    
                    Text(subtitle)
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
            }
            
            
            HStack(spacing: 16) {
                
                HStack(spacing: 6) {
                    
                    Image(systemName: "arrowshape.up.fill")
                        .foregroundColor(.orange)
                    
                    Text(upvotes)
                        .foregroundColor(.orange)
                        .font(.system(size: 14, weight: .medium))
                    
                    Divider()
                        .frame(height: 14)
                    
                    Image(systemName: "arrowshape.down")
                        .foregroundColor(.gray)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(Color.white.opacity(0.06))
                .cornerRadius(18)
                
                
                StatButton(icon: "message", value: "173")
                
                Spacer()
                
                StatButton(icon: "arrowshape.turn.up.right", value: "1.1K")
            }
        }
        .frame(maxWidth: .infinity, minHeight: 150, maxHeight: 150)
        .padding(22)
        .glassEffect(
            .clear.interactive(true),
            in: RoundedRectangle(cornerRadius: 30)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 30)
                .stroke(Color.white.opacity(0.15), lineWidth: 0.5)
        )
    }
}
#Preview {
    ResourceCard(
        image: "tuf",
        title: "A2Z DSA Sheet",
        source: "Take U Forward",
        subtitle: "Foundational Roadmap",
        upvotes: "2.3K"
    )
}

