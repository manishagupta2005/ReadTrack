//
//  FilterChip.swift
//  DevDen
//
//  Created by Manisha on 06/03/26.
//

import SwiftUI

struct FilterChip: View {
    
    var title: String
    var isSelected: Bool
    
    var body: some View {
        
        Text(title)
            .font(.system(size: 14, weight: .medium))
            .foregroundStyle(isSelected ? .black : .white)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(isSelected ? Color.orange : Color.white.opacity(0.08))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(isSelected ? Color.orange : Color.white.opacity(0.1), lineWidth: 1)
            )
            .animation(.easeInOut(duration: 0.2), value: isSelected)
    }
}
