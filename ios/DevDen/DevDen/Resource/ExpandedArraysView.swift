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
    
    var body: some View {
        
        VStack(alignment: .leading, spacing: 18) {
            
            // MARK: Header
            
            HStack {
                
                Text("Arrays I")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.white)
                
                Spacer()
                
                Image(systemName: "square.split.3x1.fill")
                    .foregroundColor(.orange)
            }
            
            
            // MARK: Description
            
            Text("Master dynamic arrays, memory layout and static array techniques.")
                .foregroundColor(.gray)
                .font(.system(size: 15))
            
            
            // MARK: Resume Button
            
            Button {
                
            } label: {
                
                HStack(spacing: 8) {
                    
                    Image(systemName: "play.fill")
                    
                    Text("Resume Learning")
                        .fontWeight(.medium)
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 44)
                .background(Color.white.opacity(0.08))
                .cornerRadius(24)
            }
            
            
            Divider()
                .background(Color.white.opacity(0.1))
            
            
            // MARK: Community Picks
            
            Text("Community Picks")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.gray)
            
            
            VStack(spacing: 12) {
                
                ResourceRow(
                    image: "tuf",
                    title: "A2Z DSA Sheet",
                    subtitle: "TakeUForward"
                )
                .onTapGesture {
                    selectedURL = URL(string: "https://takeuforward.org/strivers-a2z-dsa-course/").map { IdentifiableURL(url: $0) }
                }
                
                
                ResourceRow(
                    image: "gfg",
                    title: "Arrays Reference",
                    subtitle: "GeeksforGeeks"
                )
                .onTapGesture {
                    selectedURL = URL(string: "https://www.geeksforgeeks.org/array-data-structure/").map { IdentifiableURL(url: $0) }
                }
                
                
                ResourceRow(
                    image: "harvard",
                    title: "Lecture 2 – Arrays",
                    subtitle: "Harvard-CS50"
                )
                .onTapGesture {
                    selectedURL = URL(string: "https://cs50.harvard.edu").map { IdentifiableURL(url: $0) }
                }
            }
            
            
            // MARK: Explore
            
            NavigationLink {
                ExploreResourcesView()
            } label: {
                
                HStack {
                    Spacer()
                    
                    Text("Explore More Resources →")
                        .foregroundColor(.orange)
                    
                    Spacer()
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 28)
                .fill(Color.black)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 28)
                .stroke(Color.orange, lineWidth: 2)
        )
        .padding(.vertical, 12)
        
        
        // MARK: Web Browser
        
        .sheet(item: $selectedURL) { identifiable in
            WebView(url: identifiable.url)
        }
    }
}


#Preview {
    NavigationStack {
        ExpandedArraysView()
    }
}
