//
//  ResourcesView.swift
//  DevDen
//
//  Created by Manisha on 05/03/26.
//

import SwiftUI

struct ResourcesView: View {
    
    @State private var showArrays = false
    
    var body: some View {

        ScrollView {
            
            VStack(alignment: .leading, spacing: 25) {
               
                HStack {
                    
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.secondary)
                    
                    TextField("Search Topics", text: .constant(""))
                        .font(.system(size: 16))
                    
                    Spacer()
                    
                    Image(systemName: "mic.fill")
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 20)
                .frame(height: 55)
                .glassEffect(
                    .clear.interactive(true),
                    in: RoundedRectangle(cornerRadius: 26)
                )
                
                VStack(spacing: 12) {
                    TopicCard(title: "Basics", icon: "bolt.fill", state: .completed)
                    
                    ConnectorLine()
                    
                    if showArrays {
                        // NO .onTapGesture here.
                        // This ensures ExpandedArraysView is the sole "owner" of its touches.
                        ExpandedArraysView()
                            .transition(.opacity.combined(with: .move(edge: .top)))
                    } else {
                        TopicCard(title: "Arrays I", icon: "square.grid.3x2.fill", state: .current)
                            .contentShape(Rectangle()) // Makes the whole card tappable
                            .onTapGesture {
                                withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                                    showArrays = true
                                }
                            }
                    }
                    
                    ConnectorLine()
                    
                    TopicCard(
                        title: "Strings I",
                        icon: "chevron.left.forwardslash.chevron.right",
                        state: .locked
                    )
                    
                    ConnectorLine()
                    
                    TopicCard(
                        title: "HashMap",
                        icon: "tablecells.fill",
                        state: .locked
                    )
                    
                    ConnectorLine()
                    
                    TopicCard(
                        title: "Two Pointers",
                        icon: "video.fill",
                        state: .locked
                    )
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 30)
                
                Spacer()
                    .frame(height: 120)
            }
            .padding(.horizontal, 24)
            .padding(.top, 8)
        }
        .navigationTitle("Resources")
        .navigationBarTitleDisplayMode(.large)
    }
}

#Preview {
    NavigationStack{
        ResourcesView()
            .environment(DataStore())
    }
}
