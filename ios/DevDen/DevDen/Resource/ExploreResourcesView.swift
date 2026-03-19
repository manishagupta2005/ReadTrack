//
//  ExploreResourcesView.swift
//  DevDen
//
//  Created by Manisha on 06/03/26.
//

import SwiftUI

struct ExploreResourcesView: View {
    
    @Environment(DataStore.self) private var store
    
    @State private var selectedFilter = "All"
    @State private var searchText = ""
    
    let filters = ["All"] + ResourceType.allCases.map { $0.rawValue }
    
    var filteredResources: [Resource] {
        
        var results = store.resources
        
        // Search
        if !searchText.isEmpty {
            results = results.filter {
                $0.title.localizedCaseInsensitiveContains(searchText) ||
                $0.description.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        // Filter
        if selectedFilter != "All" {
            results = results.filter {
                $0.type.rawValue == selectedFilter
            }
        }
        
        return results
    }
    
    var body: some View {
        
        ZStack {
            
            Color.black.ignoresSafeArea()
            
            ScrollView {
                
                VStack(spacing: 20) {
                    
                    // MARK: Search
                    
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundStyle(.gray)
                        
                        TextField("Search Learning Resources", text: $searchText)
                            .foregroundStyle(.white)
                        
                        Spacer()
                        
                        Image(systemName: "mic.fill")
                            .foregroundStyle(.gray)
                    }
                    .padding(.horizontal, 16)
                    .frame(height: 50)
                    .background(Color.white.opacity(0.06))
                    .clipShape(RoundedRectangle(cornerRadius: 25))
                    
                    
                    // MARK: Filters
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 16) {
                            
                            ForEach(filters, id: \.self) { filter in
                                FilterChip(
                                    title: filter,
                                    isSelected: selectedFilter == filter
                                )
                                .onTapGesture {
                                    selectedFilter = filter
                                }
                            }
                        }
                        .padding(.vertical, 7)
                    }
                    
                    
                    // MARK: Cards
                    
                    VStack(spacing: 20) {
                        
                        if filteredResources.isEmpty {
                            
                            Text("No resources found")
                                .foregroundStyle(.gray)
                                .padding(.top, 40)
                            
                        } else {
                            
                            ForEach(filteredResources, id: \.id) { resource in
                                
                                NavigationLink {
                                    ResourceOverviewView(resource: resource)
                                } label: {
                                    ResourceCard(resource: resource)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding(.bottom, 30)
                }
                .padding(.horizontal, 16)
            }
        }
        .navigationTitle("Resources")
        .navigationBarTitleDisplayMode(.inline)
        .tint(.orange)
    }
}

#Preview {
    NavigationStack {
        ExploreResourcesView()
            .environment(DataStore())
    }
}
