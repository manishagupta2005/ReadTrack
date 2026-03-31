//
//  ContributionPage.swift
//  DevDen
//
//  Created by Admin on 27/03/26.
//

import SwiftUI


import SwiftUI

struct ProfileContributionsPage: View {
    @Environment(DataStore.self) private var dataStore
    @State private var selectedTab: String = "Contributions"
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    
                    // Top Segmented Tab Switcher
                    ProfileTabSwitcher(selectedTab: $selectedTab)
                        .padding(.horizontal)
                    
                    // Main Content Routing
                    if selectedTab == "Contributions" {
                        ContributionsTabView()
                    } else {
                        PerformanceTabView()
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle(dataStore.currentUser.username)
            .navigationBarTitleDisplayMode(.inline)

        }
    }
}

#Preview {
    ProfileContributionsPage()
        .environment(DataStore())
        .preferredColorScheme(.dark)
}
