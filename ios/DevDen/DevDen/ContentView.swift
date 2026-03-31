//
//  ContentView.swift
//  DevDen
//
//  Created by Kartik Kaushik on 10/02/26.
//

import SwiftUI

struct ContentView: View {
    @State private var selectedTab: Int = 0
    @Binding var isInCanvas: Bool
    var body: some View {
        
            TabView(selection: $selectedTab) {
                Tab("Discussion", systemImage: "person.2.fill", value: 0) {
                    DiscussionHeroPage()
                }
                .badge(2)

                Tab("Canvas", systemImage: "pencil", value: 1) {
                        CanvasHomeView()
                }

                Tab("Learn", systemImage: "book.pages.fill", value: 2) {
                        
                    ResourcesView()

                }
               

                Tab("For You", systemImage: "star.fill", value: 3) {
                        CommunityFeedView()
                }
            }
        .toolbar(isInCanvas ? .hidden : .visible, for: .tabBar)
    }
}

#Preview {
    let dataStore = DataStore()
    
    ContentView(isInCanvas: .constant(false))
        .environment(dataStore)
}
