//
//  ResourceOverviewView.swift
//  DevDen
//
//  Created by Manisha on 08/03/26.
//

import SwiftUI

struct ResourceOverviewView: View {
    
    let upvotes = "2.3K"
    
    var body: some View {
        
        ZStack {
            Color.black.ignoresSafeArea()
            
            ScrollView {
                
                VStack(alignment: .leading, spacing: 22) {
                    
                    
                    HStack(spacing: 16) {
                        
                        Image("tuf")
                            .resizable()
                            .scaledToFill()
                            .frame(width: 120, height: 120)
                            .clipShape(RoundedRectangle(cornerRadius: 22))
                        
                        VStack(alignment: .leading, spacing: 6) {
                            
                            Text("A2Z DSA Sheet")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(.primary)
                            
                            // Source
                            Text("(Take U Forward)")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.primary)
                            
                            // Subtitle
                            Text("Foundational Roadmap")
                                .foregroundColor(.secondary)
                                .font(.system(size: 14))
                        }
                        
                        Spacer()
                    }
                    
                    
                    // MARK: Description
                    
                    VStack(alignment: .leading, spacing: 10) {
                        
                        Text("Description")
                            .font(.headline)
                            .foregroundColor(.primary)
                        
                        Text("A step-by-step problem roadmap for mastering core DSA concepts.")
                            .font(.footnote)
                            .foregroundColor(.secondary)
                    }
                    
                    
                    // MARK: Info
                    
                    VStack(alignment: .leading, spacing: 10) {
                        
                        HStack {
                            Text("Level")
                                .foregroundColor(.primary)
                                .frame(width: 80, alignment: .leading)
                            
                            Text("Beginner → Intermediate")
                                .foregroundColor(.white)
                        }
                        
                        HStack {
                            Text("Topic")
                                .foregroundColor(.primary)
                                .frame(width: 80, alignment: .leading)
                            
                            Text("Arrays fundamentals, patterns")
                                
                        }
                        
                        HStack {
                            Text("Format")
                                .foregroundColor(.primary)
                                .frame(width: 80, alignment: .leading)
                            
                            Text("Practice-driven")
                                
                        }
                    }
                    
                    
                    Button {
                        
                    } label: {
                        
                        HStack {
                            Image(systemName: "arrow.up.right.circle.fill")
                            
                            Text("Open Resources")
                                .fontWeight(.medium)
                        }
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color.orange)
                        .cornerRadius(30)
                    }
                    
                
                    
                    HStack(spacing: 16) {
                        
                        HStack(spacing: 6) {
                            
                            Image(systemName: "arrowshape.up.fill")
                                .foregroundColor(.orange)
                            
                            Text(upvotes)
                                .foregroundColor(.orange)
                                .font(.system(size: 14, weight: .medium))
                            
                            Divider()
                                .frame(height: 14)
                            
                            Image(systemName: "arrowshape.down")
                               
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(Color.white.opacity(0.06))
                        .cornerRadius(18)
                        
                        StatButton(icon: "message", value: "173")
                        
                        Spacer()
                        
                        StatButton(icon: "arrowshape.turn.up.right", value: "1.1K")
                    }
                    
                    
                    // MARK: Comments
                    
                    Text("Comments")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    CommentCard()
                }
                .padding(24)
            }
        }
        .navigationTitle("Overview")
        .navigationBarTitleDisplayMode(.inline)
        .tint(.orange)
    }
}

#Preview {
    NavigationStack {
        ResourceOverviewView()
    }
}
