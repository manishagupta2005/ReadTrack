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
       
        if !searchText.isEmpty {
            results = results.filter {
                $0.title.localizedCaseInsensitiveContains(searchText) ||
                $0.description.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        if selectedFilter != "All" {
            results = results.filter {
                $0.type.rawValue == selectedFilter
            }
        }
        
        return results
    }
    
    var body: some View {
        
        ScrollView {
            
            VStack(spacing: 20) {
               
                
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.secondary)
                    
                    TextField("Search Learning Resources", text: $searchText)
                    
                    Spacer()
                    
                    Image(systemName: "mic.fill")
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 16)
                .frame(height: 50)
                .background(.thinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 25))
                
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        
                        ForEach(filters, id: \.self) { filter in
                            FilterChip(
                                title: filter,
                                isSelected: selectedFilter == filter
                            ) {
                                selectedFilter = filter
                            }
                        }
                    }
                    .padding(.vertical, 7)
                }
                
                
                
                VStack(spacing: 20) {
                    
                    if filteredResources.isEmpty {
                        
                        Text("No resources found")
                            .foregroundStyle(.secondary)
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
        .navigationTitle("Resources")
        .navigationBarTitleDisplayMode(.inline)
    }
}


struct FilterChip: View {
    
    var title: String
    var isSelected: Bool
    var action: () -> Void
    
    var body: some View {
        
        Button(action: action) {
            
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(isSelected ? Color.accentColor : Color(.systemGray5))
                )
                .foregroundStyle(isSelected ? .white : .primary)
        }
        .buttonStyle(.plain)
        .animation(.easeInOut(duration: 0.2), value: isSelected)
    }
}


#Preview {
    NavigationStack {
        ExploreResourcesView()
            .environment(DataStore())
    }
}
