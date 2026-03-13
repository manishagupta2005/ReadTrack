//
//  ExploreResourcesView.swift
//  DevDen
//
//  Created by Manisha on 06/03/26.
//

import SwiftUI

struct ExploreResourcesView: View {
    
    @State private var selectedFilter = "All"
    
    let filters = ["All","Practice","Theory","Videos"]
    
    var body: some View {
        
        ZStack {
            
            Color.black.ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                
                VStack(spacing: 20) {
                    
                    // MARK: Search Bar
                    
                    HStack {
                        
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.gray)
                        
                        TextField("Search Learning Resources", text: .constant(""))
                            .foregroundColor(.white)
                        
                        Spacer()
                        
                        Image(systemName: "mic.fill")
                            .foregroundColor(.gray)
                    }
                    .padding(.horizontal,16)
                    .frame(height:50)
                    .background(Color.white.opacity(0.06))
                    .cornerRadius(25)
                    
                    
                    // MARK: Filters
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        
                        HStack(spacing:16){
                            
                            ForEach(filters,id:\.self){ filter in
                                
                                FilterChip(
                                    title: filter,
                                    isSelected: selectedFilter == filter
                                )
                                .onTapGesture {
                                    selectedFilter = filter
                                }
                            }
                        }
                        .padding(.vertical,7)
                    }
                    
                    
                    // MARK: Resource Cards
                    
                    VStack(spacing:24){
                        
                        NavigationLink {
                            ResourceOverviewView()
                        } label: {
                            ResourceCard(
                                image: "tuf",
                                title: "A2Z DSA Sheet",
                                source: "Take U Forward",
                                subtitle: "Foundational Roadmap",
                                upvotes: "2.3K"
                            )
                        }
                        .buttonStyle(.plain)
                        
                        
                        NavigationLink {
                            ResourceOverviewView()
                        } label: {
                            ResourceCard(
                                image: "tuf",
                                title: "Intro to Algorithms",
                                source: "CLRS",
                                subtitle: "Algorithmic Reference",
                                upvotes: "2.1K"
                            )
                        }
                        .buttonStyle(.plain)
                        
                        
                        NavigationLink {
                            ResourceOverviewView()
                        } label: {
                            ResourceCard(
                                image: "harvard",
                                title: "Lecture 2 - Arrays",
                                source: "Harvard CS50",
                                subtitle: "Foundational DSA Topic",
                                upvotes: "1K"
                            )
                        }
                        .buttonStyle(.plain)
                        
                        
                        NavigationLink {
                            ResourceOverviewView()
                        } label: {
                            ResourceCard(
                                image: "gfg",
                                title: "Arrays Reference",
                                source: "GeeksforGeeks",
                                subtitle: "Foundational DSA Topic",
                                upvotes: "1.5K"
                            )
                        }
                        .buttonStyle(.plain)
                        
                        
                        NavigationLink {
                            ResourceOverviewView()
                        } label: {
                            ResourceCard(
                                image: "gfg",
                                title: "Arrays Sheet",
                                source: "NeetCode",
                                subtitle: "Foundational DSA Topic",
                                upvotes: "1.5K"
                            )
                        }
                        .buttonStyle(.plain)
                    }
                    
                    .padding(.bottom,30)
                }
                .padding(.horizontal,16)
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
    }
}
