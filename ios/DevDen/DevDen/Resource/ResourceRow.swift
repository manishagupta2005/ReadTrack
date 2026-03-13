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
    
    var body: some View {
        
        HStack {
            
            
            Image(image)
                .resizable()
                .scaledToFit()
                .frame(width: 80, height: 80)
               
            VStack(alignment: .leading) {
                
                Text(title)
                    .foregroundColor(.white)
                    .font(.headline)
                
                Text(subtitle)
                    .foregroundColor(.gray)
                    .font(.subheadline)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(.gray)
        }
        .padding(.horizontal,15)
        .frame(height: 60)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.white.opacity(0.06))
        )
    }
}

#Preview {
    ResourceRow(
        image: "tuf",
        title: "A2Z DSA Sheet",
        subtitle: "TakeUForward"
    )
    .background(.black)
}
