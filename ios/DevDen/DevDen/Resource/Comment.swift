//
//  Comment.swift
//  DevDen
//
//  Created by Manisha on 08/03/26.
//

import Foundation

struct Comment: Identifiable {
    
    let id = UUID()
    let name: String
    let text: String
    let level: Int
    let avatar: String
}
