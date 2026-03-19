//
//  StatView.swift
//  DevDen
//
//  Created by Manisha on 19/03/26.
//

import SwiftUI

struct StatView: View {
    
    var icon: String
    var value: String
    
    var body: some View {
        
        HStack(spacing: 6) {
            
            Image(systemName: icon)
                .font(.caption)
            
            Text(value)
                .font(.caption)
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Color.white.opacity(0.08))
        .clipShape(Capsule())
    }
}
