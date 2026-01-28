//
//  ContentView.swift
//  schematic
//
//  Created by Manisha on 28/01/26.
//

import SwiftUI

struct ContentView: View {

    var body: some View {
        VStack {
            TabView {
                Tab("Chat", systemImage: "person.2.fill") {
              
                }
                .badge(2)
                
                
                Tab("Canvas", systemImage: "pencil") {
                
                }
                
                
                Tab("Learn", systemImage: "book.pages.fill") {
                }
                .badge("!")
                
                Tab("For You", systemImage: "star.fill") {
                }
                
            }
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
