//
//  ResourceCard.swift
//  DevDen
//
//  Created by Manisha on 06/03/26.
//

import SwiftUI

struct ResourceCard: View {
    
    let resource: Resource
    @State private var showShare = false
    
    var body: some View {
        
        VStack(alignment: .leading, spacing: 14) {
            
         
            
            HStack(spacing: 18) {
                
                Image(resource.imageName)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 80, height: 80)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                
                VStack(alignment: .leading, spacing: 6) {
                    
                    Text(resource.title)
                        .font(.headline)
                        .bold()
                    
                    Text(resource.source)
                        .font(.subheadline)
                        .bold()
                    
                    Text(resource.description)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                
                Spacer()
            }
            
          
            
            HStack(spacing: 12) {
               
                HStack(spacing: 6) {
                    Image(systemName: "arrowshape.up.fill")
                    Text(format(resource.upvotes))
                }
                .foregroundColor(.accentColor)
                .padding(10)
                .background(Color(.systemGray6))
                .clipShape(Capsule())
                
                
                HStack(spacing: 6) {
                    Image(systemName: "message")
                    Text("\(resource.comments)")
                }
                .padding(10)
                .background(Color(.systemGray6))
                .clipShape(Capsule())
                
                
                Spacer()
                
               
                Button {
                        showShare = true
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "arrowshape.turn.up.right")
                            Text(format(resource.shares))
                        }
                    }
                    .buttonStyle(.plain)   
                    .padding(10)
                    .background(Color(.systemGray6))
                    .clipShape(Capsule())
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 22)
                .fill(.background)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22)
                .stroke(Color(.separator))
        )
       
        .sheet(isPresented: $showShare) {
            if let link = resource.link {
                ShareSheet(items: [resource.title, link])
            }
        }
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
            title: "Introduction to algo",
            source: "TakeUForward",
            description: "Complete roadmap for DSA preparation",
          
            imageName: "tuf", 
            createdAt: .now,
            type: .practice,
            upvotes: 2300,
            comments: 173,
            shares: 1100
        )
    )
    .padding()
}
