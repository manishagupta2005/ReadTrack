//
//  ResourceOverviewView.swift
//  DevDen
//
//  Created by Manisha on 08/03/26.
//

import SwiftUI

struct IdentifiableURL: Identifiable {
    let id = UUID()
    let url: URL
}

struct ResourceOverviewView: View {
    
    @Environment(DataStore.self) private var store
    
    @State private var selectedURL: IdentifiableURL?
    @State private var showShare = false
    
    let resource: Resource
    
    var author: User? {
        store.user(for: resource.createdBy)
    }
    
    var body: some View {
        
        ScrollView {
            
            VStack(alignment: .leading, spacing: 24) {
               
                HStack(spacing: 16) {
                    
                    Image(resource.imageName)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 110, height: 110)
                        .clipShape(RoundedRectangle(cornerRadius: 24))
                    
                    VStack(alignment: .leading, spacing: 6) {
                        
                        Text(resource.title)
                            .font(.title3)
                            .bold()
                        
                        Text("(\(resource.source))")
                            .font(.headline)
                            .bold()
                        
                        Text(resource.description)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    
                    Spacer()
                }
                
                
                
                VStack(alignment: .leading, spacing: 8) {
                    
                    Text("Description")
                        .font(.headline)
                    
                    Text(resource.overViewDescription ?? resource.description)
                        .foregroundStyle(.secondary)
                }
                
                VStack(spacing: 8) {
                    
                    if let level = resource.level {
                        HStack {
                            Text("Level").bold()
                            Spacer()
                            Text(level).foregroundStyle(.secondary)
                        }
                    }
                    
                    if let topic = resource.topic {
                        HStack {
                            Text("Topic").bold()
                            Spacer()
                            Text(topic).foregroundStyle(.secondary)
                        }
                    }
                    
                    if let format = resource.format {
                        HStack {
                            Text("Format").bold()
                            Spacer()
                            Text(format).foregroundStyle(.secondary)
                        }
                    }
                }
                
                
                Button {
                    if let link = resource.link,
                       let url = URL(string: link) {
                        selectedURL = IdentifiableURL(url: url)
                    }
                } label: {
                    HStack {
                        Image(systemName: "arrow.up.right.circle.fill")
                        Text("Open Resource")
                            .font(.headline)
                    }
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(Color.accentColor)
                    .foregroundStyle(.white)
                    .clipShape(Capsule())
                }
                
                
                HStack(spacing: 16) {
                    
                    HStack(spacing: 6) {
                        Image(systemName: "arrowshape.up.fill")
                        Text(format(resource.upvotes))
                    }
                    .foregroundColor(.accentColor)
                    .padding(10)
                    .background(Color(.systemGray6))
                    .clipShape(Capsule())
                    
                    HStack(spacing: 6) {
                        Image(systemName: "message")
                        Text("\(resource.comments)")
                    }
                    .padding(10)
                    .background(Color(.systemGray6))
                    .clipShape(Capsule())
                    
                    
                    Spacer()
                    
                    Button {
                            showShare = true
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "arrowshape.turn.up.right")
                                Text(format(resource.shares))
                            }
                        }
                        .buttonStyle(.plain)
                        .padding(10)
                        .background(Color(.systemGray6))
                        .clipShape(Capsule())
                }
                
                
                Text("Comments")
                    .font(.title2)
                    .bold()
                
                CommentCard(resourceId: resource.id)
            }
            .padding(20)
        }
        .navigationTitle("Overview")
        .navigationBarTitleDisplayMode(.inline)
        
        .sheet(item: $selectedURL) {
            WebView(url: $0.url)
        }
        
      
        .sheet(isPresented: $showShare) {
            if let link = resource.link {
                ShareSheet(items: [resource.title, link])
            }
        }
    }
}

#Preview {
        NavigationStack {
            ResourceOverviewView(
                resource: Resource(
                    id: UUID(),
                    createdBy: UUID(),
                    title: "A2Z DSA Sheet",
                    source: "TakeUForward",
                    description: "Complete roadmap for DSA preparation",
                    imageName: "tuf",
                    createdAt: .now,
                    type: .practice,
                    upvotes: 1200,
                    comments: 80,
                    shares: 300,
                    level: "Beginner → Intermediate",
                    topic: "DSA, Patterns",
                    format: "Practice",
                    overViewDescription: "Structured roadmap for mastering DSA",
                    link: "https://takeuforward.org/strivers-a2z-dsa-course/"
                )
            )
            .environment(DataStore())
        }
    }
    

