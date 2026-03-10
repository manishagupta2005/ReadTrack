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
                NavigationStack {
                    CommunityFeedView()
                }
                .tabItem {
                    Label("Discussion", systemImage: "person.2.fill")
                }
                .badge(2)
                .tag(0)

                NavigationStack {
                    NavigationLink("canvas") {
                        CanvasView()
                            .onAppear { isCanvasOverlayActive = true }
                            .onDisappear { isCanvasOverlayActive = false }
                    }
                }
                .tabItem {
                    Label("Canvas", systemImage: "pencil")
                }
                .tag(1)
                

//                SplashScreenView()
                ResourcesView()
                    .tabItem {
                        Label("Learn", systemImage: "book.pages.fill")
                    }
                    .badge("!")
                    .tag(2)

                Text("For You")
                    .tabItem {
                        Label("For You", systemImage: "star.fill")
                    }
                    .tag(3)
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
