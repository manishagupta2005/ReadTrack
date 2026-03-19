//
//  ResourceOverviewView.swift
//  DevDen
//
//  Created by Manisha on 08/03/26.
//

import SwiftUI

struct ResourceOverviewView: View {
    
    @Environment(DataStore.self) private var store
    
    let resource: Resource
    
    var author: User? {
        store.user(for: resource.createdBy)
    }
    
    var body: some View {
        
        ZStack {
            Color.black.ignoresSafeArea()
            
            ScrollView {
                
                VStack(alignment: .leading, spacing: 22) {
                    
                    // MARK: Header
                    
                    HStack(spacing: 16) {
                        
                        if let mediaURL = resource.mediaURL,
                           let url = URL(string: mediaURL) {
                            
                            AsyncImage(url: url) { image in
                                image
                                    .resizable()
                                    .scaledToFill()
                            } placeholder: {
                                RoundedRectangle(cornerRadius: 22)
                                    .fill(Color.white.opacity(0.1))
                            }
                            .frame(width: 120, height: 120)
                            .clipShape(RoundedRectangle(cornerRadius: 22))
                            
                        } else {
                            
                            RoundedRectangle(cornerRadius: 22)
                                .fill(Color.white.opacity(0.1))
                                .frame(width: 120, height: 120)
                                .overlay(
                                    Image(systemName: "doc.text")
                                        .foregroundStyle(.gray)
                                )
                        }
                        
                        
                        VStack(alignment: .leading, spacing: 6) {
                            
                            Text(resource.title)
                                .font(.system(size: 18, weight: .bold))
                                .foregroundStyle(.white)
                            
                            if let author {
                                Text(author.username)
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundStyle(.gray)
                            }
                            
                            Text(resource.createdAt, style: .date)
                                .foregroundStyle(.secondary)
                                .font(.system(size: 14))
                            
                            // 🔥 Type Badge
                            Text(resource.type.rawValue)
                                .font(.caption)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(Color.orange.opacity(0.2))
                                .foregroundStyle(.orange)
                                .clipShape(Capsule())
                        }
                        
                        Spacer()
                    }
                    
                    
                    // MARK: Description
                    
                    VStack(alignment: .leading, spacing: 10) {
                        
                        Text("Description")
                            .font(.headline)
                            .foregroundStyle(.white)
                        
                        Text(resource.description)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    
                    
                    // MARK: Open Resource
                    
                    if let mediaURL = resource.mediaURL,
                       let url = URL(string: mediaURL) {
                        
                        Link(destination: url) {
                            
                            HStack {
                                Image(systemName: "arrow.up.right.circle.fill")
                                
                                Text("Open Resource")
                                    .fontWeight(.medium)
                            }
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(Color.orange)
                            .clipShape(RoundedRectangle(cornerRadius: 30))
                        }
                    }
                    
                    
                    // MARK: Comments
                    
                    Text("Comments")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundStyle(.white)
                    
                    Text("Comments will be available when resources support discussions.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                .padding(24)
            }
        }
        .navigationTitle("Overview")
        .navigationBarTitleDisplayMode(.inline)
        .tint(.orange)
    }
}

