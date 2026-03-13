//
//  ContentView.swift
//  DevDen
//
//  Created by Kartik Kaushik on 10/02/26.
//

import SwiftUI

struct ContentView: View {
    @State private var selectedTab: Int = 0
    @State private var isCanvasOverlayActive: Bool = false
    var body: some View {
        ZStack {
            TabView(selection: $selectedTab) {
                Tab("Discussion", systemImage: "person.2.fill", value: 0) {
                    NavigationStack {
                        CommunityFeedView()
                    }
                }
                .badge(2)
                
                Tab("Canvas", systemImage: "pencil", value: 1) {
                    NavigationStack {
                        NavigationLink("canvas") {
                            CanvasView()
                                .onAppear { isCanvasOverlayActive = true }
                                .onDisappear { isCanvasOverlayActive = false }
                        }
                    }
                }
                
                Tab("Learn", systemImage: "book.pages.fill", value: 2) {
                    ResourcesView()
                }
                .badge("!")
                
                Tab("For You", systemImage: "star.fill", value: 3) {
                    Text("For You")
                }
            }
            .opacity(isCanvasOverlayActive ? 0 : 1)

            if isCanvasOverlayActive {
                CanvasView()
            }
        }
    }
}


#Preview {
    ContentView()
}
