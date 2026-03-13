//
//  Components.swift
//  DevDen
//
//  Created by Manisha on 28/02/26.
//

import SwiftUI

func passwordField(
    _ title: String,
    _ text: Binding<String>,
    _ show: Binding<Bool>
) -> some View {
    
    VStack(alignment: .leading, spacing: 8) {
        
        Text(title)
            .foregroundColor(.primary)
        
        HStack {
            
            Image(systemName: "lock.fill")
                .foregroundColor(.secondary)
            
            Group {
                if show.wrappedValue {
                    TextField("Enter \(title)", text: text)
                } else {
                    SecureField("Enter \(title)", text: text)
                }
            }
            
            Spacer()
            
            Button {
                show.wrappedValue.toggle()
            } label: {
                Image(systemName: show.wrappedValue ? "eye" : "eye.slash")
                    .foregroundColor(.secondary)
            }
        }
        .padding(.horizontal, 20)
        .frame(height: 56)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(30)
    }
}
