//
//  ConnectorLine.swift
//  DevDen
//
//  Created by Manisha on 05/03/26.
//

import SwiftUI

struct ConnectorLine: View {
    
    var body: some View {
        
        Rectangle()
            .fill(Color.white.opacity(0.15))
            .frame(width: 2, height: 50)
            .frame(maxWidth: .infinity)
    }
}
