//
//  StatButton.swift
//  DevDen
//
//  Created by Manisha on 06/03/26.
//

import SwiftUI

struct StatButton: View {
    
    var icon: String
    var value: String
    
    var body: some View {
        
        VStack(spacing: 4) {
            
            Image(systemName: icon)
                .foregroundColor(.orange)
                .font(.system(size: 16))
            
            Text(value)
                
                .font(.system(size: 13, weight: .medium))
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
       
        .cornerRadius(14)
    }
}
