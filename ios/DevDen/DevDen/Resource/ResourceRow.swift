//
//  ResourceRow.swift
//  DevDen
//
//  Created by Manisha on 06/03/26.
//


import SwiftUI

struct ResourceRow: View {
    
    let resource: Resource   
    
    var body: some View {
        HStack(spacing: 16) {
            
            Image(resource.imageName)
                .resizable()
                .scaledToFill()
                .frame(width: 50, height: 50)
                .clipShape(RoundedRectangle(cornerRadius: 10))
            
            VStack(alignment: .leading, spacing: 2) {
                
                Text(resource.title)
                    .font(.subheadline.bold())
                
                Text(resource.source)
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundStyle(.secondary)
        }
        .padding(14)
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

