//
//  ContentView.swift
//  DevDen
//
//  Created by Kartik Kaushik on 10/02/26.
//

import SwiftUI

struct ContentView: View {
    @State private var isCanvas: Bool = false
    var body: some View {
        VStack {
            TabView {
                Tab("Discussion", systemImage: "person.2.fill") {
                    // Provide valid content for the tab
                    Text("Discussion")
                }
                .badge(2)

                Tab("Canvas", systemImage: "pencil") {
                    NavigationStack {
                        CanvasView()
                    }
                    // Update state in a lifecycle-safe way
                    .onAppear { isCanvas = true }
                    .onDisappear { isCanvas = false }
                }

                Tab("Learn", systemImage: "book.pages.fill") {
                    Text("Learn")
                }
                .badge("!")

                Tab("For You", systemImage: "star.fill") {
                    Text("For You")
                }
            }
            .opacity(isCanvas ? 0 : 1)
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
