//
//  ResourceCard.swift
//  DevDen
//
//  Created by Manisha on 06/03/26.
//

import SwiftUI

struct ResourceCard: View {
    
    let resource: Resource
    
    var body: some View {
        
        VStack(alignment: .leading, spacing: 14) {
            
            HStack(spacing: 14) {
                
                AsyncImage(url: URL(string: resource.mediaURL ?? "")) { image in
                    image.resizable()
                } placeholder: {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.white.opacity(0.1))
                }
                .frame(width: 70, height: 70)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                
             
                VStack(alignment: .leading, spacing: 4) {
                    
                    Text(resource.title)
                        .font(.headline)
                        .foregroundStyle(.white)
                    
                    Text(resource.description)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                
                Spacer()
            }
            
            
            // MARK: Stats
            
            HStack(spacing: 16) {
                
                StatView(icon: "arrowshape.up.fill", value: format(resource.upvotes))
                
                StatView(icon: "message", value: "\(resource.comments)")
                
                Spacer()
                
                StatView(icon: "arrowshape.turn.up.right", value: format(resource.shares))
                
               
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 22)
                .fill(Color.white.opacity(0.06))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22)
                .stroke(Color.white.opacity(0.05))
        )
    }
}


func format(_ num: Int) -> String {
    if num >= 1000 {
        return String(format: "%.1fK", Double(num)/1000)
    }
    return "\(num)"
}


#Preview {
    
        
        ResourceCard(
            resource: Resource(
                id: UUID(),
                createdBy: UUID(),
                title: "A2Z DSA Sheet",
                description: "Foundational Roadmap",
                mediaURL: nil,
                createdAt: .now,
                type: .practice,
                upvotes: 2300,
                comments: 173,
                shares: 1100
            )
        )
        .padding()
    }

