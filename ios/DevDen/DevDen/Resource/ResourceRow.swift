
//
//  ResourceRow.swift
//  DevDen
//
//  Created by Manisha on 06/03/26.
//


import SwiftUI

struct ResourceRow: View {
    
    var image: String
    var title: String
    var subtitle: String
    
    private let shape = RoundedRectangle(cornerRadius: 22)
    
    var body: some View {
        
        HStack(spacing: 16) {
            VStack {
                Image(image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 50, height: 60)
                
            }
            
            VStack(alignment: .leading, spacing: 2) {
                
                Text(title)
                    .font(.headline .bold())
                
                Text(subtitle)
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundStyle(.secondary)
        }
        .padding(14)
        
        .background(shape.fill(.clear))
        
        .glassEffect(.clear.interactive(true), in: shape)
    }
}

#Preview {
    
    ZStack {
        
        Color(.systemBackground)
            .ignoresSafeArea()
        
        VStack(spacing: 16) {
            
            ResourceRow(
                image: "tuf",
                title: "A2Z DSA Sheet",
                subtitle: "TakeUForward"
            )
            
            ResourceRow(
                image: "gfg",
                title: "Arrays Reference",
                subtitle: "GeeksforGeeks"
            )
            
            ResourceRow(
                image: "harvard",
                title: "Lecture 2 – Arrays",
                subtitle: "Harvard CS50"
            )
        }
        .padding()
    }
}

