//
//  ExpandedArraysView.swift
//  DevDen
//
//  Created by Manisha on 06/03/26.
//

import SwiftUI

struct ExpandedArraysView: View {
    
    struct IdentifiableURL: Identifiable {
        let id = UUID()
        let url: URL
    }
    
    @State private var selectedURL: IdentifiableURL?
    
    private let shape = RoundedRectangle(cornerRadius: 32, style: .continuous)
    
    var body: some View {
        
        VStack(alignment: .leading, spacing: 22) {
            
            // MARK: Header
            
            HStack {
                Text("Arrays I")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundStyle(.white)
                
                Spacer()
                
                Image(systemName: "square.grid.3x2.fill")
                    .font(.title2)
                    .foregroundStyle(.orange)
            }
            
            Text("Master dynamic arrays, memory layout and static array techniques.")
                .font(.headline)
                .foregroundStyle(.secondary)
            
            
            // MARK: Resume Button
            
            Button {
                print("Hello hye")
            } label: {
                HStack(spacing: 10) {
                    
                    Image(systemName: "play.fill")
                        .font(.title2)
                    
                    Text("Resume Learning")
                        .font(.headline.bold())
                }
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(Color.white.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 26))
            }
            
            Divider()
            
            
            // MARK: Community Picks
            
            Text("Community Picks")
                .font(.title3.bold())
                .foregroundStyle(.secondary)
            
            
            VStack(spacing: 14) {
                
                ResourceRow(
                    image: "tuf",
                    title: "A2Z DSA Sheet",
                    subtitle: "TakeUForward"
                )
                .onTapGesture {
                    selectedURL = URL(string: "https://takeuforward.org/strivers-a2z-dsa-course/")
                        .map { IdentifiableURL(url: $0) }
                }
                
                ResourceRow(
                    image: "gfg",
                    title: "Arrays Reference",
                    subtitle: "GeeksforGeeks"
                )
                .onTapGesture {
                    selectedURL = URL(string: "https://www.geeksforgeeks.org/array-data-structure/")
                        .map { IdentifiableURL(url: $0) }
                }
                
                ResourceRow(
                    image: "harvard",
                    title: "Lecture 2 – Arrays",
                    subtitle: "Harvard CS50"
                )
                .onTapGesture {
                    selectedURL = URL(string: "https://cs50.harvard.edu")
                        .map { IdentifiableURL(url: $0) }
                }
            }
            
            
            // MARK: Navigation (WORKING)
            
            
            NavigationLink(destination: ExploreResourcesView()) {
                HStack {
                    Spacer()
                    Text("Explore More Resources →")
                        .font(.headline)
                        .foregroundStyle(.orange)
                    Spacer()
                }
                .padding(.vertical, 16) // Give it a bigger hit target
                .frame(maxWidth: .infinity)
                .background(Color.white.opacity(0.001)) // Invisible but catches taps
                .contentShape(Rectangle()) // 🔥 CRITICAL: Tells SwiftUI this area is tappable
            }
            .buttonStyle(.plain)
        }
        .padding(24)
        .frame(maxWidth: 420)
        .background(shape.fill(.clear))
        .overlay(
            shape.stroke(Color.orange, lineWidth: 2)
                .allowsHitTesting(false)   // 🔥 prevents blocking taps
        )
        .sheet(item: $selectedURL) { identifiable in
            WebView(url: identifiable.url)
        }
    }
}

#Preview {
    NavigationStack {
        ScrollView {
            VStack(spacing: 40) {
                ExpandedArraysView()
            }
            .padding()
        }
    }
    .environment(DataStore())
}
