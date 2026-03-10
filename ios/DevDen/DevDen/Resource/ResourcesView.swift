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
        
        NavigationStack {

                
                ScrollView(showsIndicators: false) {
                    
                    VStack(alignment: .leading, spacing: 24) {
                        
                       
                        
                        Text("Resources")
                            .font(.system(size: 34, weight: .bold))
                            .foregroundColor(.white)
                        
                        HStack {
                            
                            Image(systemName: "magnifyingglass")
                                .foregroundColor(.gray)
                            
                            TextField("Search Topics", text: .constant(""))
                                .foregroundColor(.white)
                            
                            Spacer()
                            
                            Image(systemName: "mic.fill")
                                .foregroundColor(.gray)
                        }
                        .padding(.horizontal, 16)
                        .frame(height: 52)
                        .glassEffect(.clear.interactive(true),
                                     in: RoundedRectangle(cornerRadius: 26))
                        .overlay(
                            RoundedRectangle(cornerRadius: 26)
                                .stroke(Color.white.opacity(0.1), lineWidth: 0.5)
                        )
                        
                        
                        VStack(spacing: 0) {
                            
                            TopicCard(
                                title: "Basics",
                                icon: "bolt.fill",
                                state: .completed
                            )
                            
                            ConnectorLine()
                            
                            
                            if showArrays {
                                
                                ExpandedArraysView()
                                    .transition(.opacity)
                                
                            } else {
                                
                                TopicCard(
                                    title: "Arrays I",
                                    icon: "square.split.3x1.fill",
                                    state: .current
                                )
                                .onTapGesture {
                                    
                                    withAnimation(.spring(
                                        response: 0.4,
                                        dampingFraction: 0.85
                                    )) {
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
                                icon: "tablecells",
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
                    .padding(.top, 10)
                }
            
        }
    }
}

#Preview {
    ResourcesView()
}
