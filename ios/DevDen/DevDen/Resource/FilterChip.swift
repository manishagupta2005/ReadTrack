//
//  FilterChip.swift
//  DevDen
//
//  Created by Manisha on 06/03/26.
//

import SwiftUI

struct FilterChip: View {
    
    var title:String
    var isSelected:Bool
    
    var body: some View {
        
        Text(title)
            .font(.system(size:14,weight:.medium))
            .foregroundColor(isSelected ? .black : .white)
            .padding(.horizontal,16)
            .padding(.vertical,8)
            .background(
                isSelected ?
                Color.orange :
                Color.white.opacity(0.08)
            )
            .cornerRadius(20)
    }
}
