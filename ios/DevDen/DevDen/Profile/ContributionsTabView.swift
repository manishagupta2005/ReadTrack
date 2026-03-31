//
//  ContributionsTabView.swift
//  DevDen
//
//  Created by Admin on 27/03/26.
//


import SwiftUI

enum ProfileFeedItem: Identifiable {
    case post(PostModel)
    case resource(Resource)
    
    var id: UUID {
        switch self {
        case .post(let p): return p.id
        case .resource(let r): return r.id
        }
    }
    
    var upvotes: Int {
        switch self {
        case .post(let p): return p.upvotes
        case .resource(let r): return r.upvotes
        }
    }
    
    var type: String {
        switch self {
        case .post: return "Posts"
        case .resource: return "Resources"
        }
    }
}

struct ContributionsTabView: View {
    @Environment(DataStore.self) private var dataStore
    
    @State private var selectedFilter: String = "All"
    @State private var isAscendingSort: Bool = false
    
    let filters = ["All", "Posts", "Resources"]
    
    var body: some View {
        VStack(spacing: 16) {
        
            StatsSummaryRow()
            
            VStack(spacing: 12) {
                ProfileBubbleFilter(filters: filters, selected: $selectedFilter)
                
                HStack {
                    Text("Sorted by:")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    
                    Button {
                        withAnimation { isAscendingSort.toggle() }
                    } label: {
                        HStack(spacing: 4) {
                            Text(isAscendingSort ? "Lowest Rated" : "Top Rated")
                                .foregroundStyle(.orange)
                                .fontWeight(.semibold)
                            Image(systemName: "arrow.up.arrow.down")
                                .foregroundStyle(.orange)
                                .font(.caption)
                        }
                    }
                    Spacer()
                }
                .padding(.horizontal)
            }
            
            // Filtered and Bubble-Sorted Feed
            LazyVStack(spacing: 16) {
                ForEach(sortedAndFilteredFeed) { item in
                    switch item {
                    case .post(let post):
                        // Using your EXACT existing PostCardView from PostCards.swift
                        PostCardView(post: post) {
                            // Handle navigation or tap here
                            print("Tapped post: \(post.title)")
                        }
                    case .resource(let resource):
                        // Custom minimal card for resources
                        ResourceProfileCard(resource: resource)
                    }
                }
            }
            .padding(.horizontal)
        }
    }
    
    // MARK: - Filter & Bubble Sort Logic
    private var sortedAndFilteredFeed: [ProfileFeedItem] {
        var rawItems: [ProfileFeedItem] = []
        let currentUser = dataStore.currentUser
        
        // 1. Fetch Data
        let myPosts = dataStore.posts.filter { $0.authorId == currentUser.id }
        let myResources = dataStore.resources.filter { $0.createdBy == currentUser.id }
        
        rawItems.append(contentsOf: myPosts.map { .post($0) })
        rawItems.append(contentsOf: myResources.map { .resource($0) })
        
        // 2. Apply Bubble Filter
        if selectedFilter != "All" {
            rawItems = rawItems.filter { $0.type == selectedFilter }
        }
        
        // 3. Apply Bubble Sort Algorithm
        let n = rawItems.count
        if n > 1 {
            for i in 0..<n {
                for j in 0..<(n - i - 1) {
                    let shouldSwap = isAscendingSort ?
                        (rawItems[j].upvotes > rawItems[j+1].upvotes) :
                        (rawItems[j].upvotes < rawItems[j+1].upvotes)
                    
                    if shouldSwap {
                        let temp = rawItems[j]
                        rawItems[j] = rawItems[j+1]
                        rawItems[j+1] = temp
                    }
                }
            }
        }
        
        return rawItems
    }
}

#Preview("Contributions Tab") {
    ScrollView {
        ContributionsTabView()
            .padding()
    }
    .environment(DataStore())
}
