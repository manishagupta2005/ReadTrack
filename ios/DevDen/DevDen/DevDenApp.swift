//
//  DevDenApp.swift
//  DevDen
//
//  Created by Kartik Kaushik on 10/02/26.
//

import SwiftUI

@main
struct DevDenApp: App {
    @State private var dataStore = DataStore()
    
    var body: some Scene {
        WindowGroup {
            ContentView(isInCanvas: .constant(false))
                .environment(dataStore)
               // .preferredColorScheme(.dark)
//                .preferredColorScheme(.dark)
        }
    }
}

