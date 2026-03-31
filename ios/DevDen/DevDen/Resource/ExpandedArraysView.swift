//
//  ExpandedArraysView.swift
//  DevDen
//
//  Created by Manisha on 06/03/26.
//

import SwiftUI

struct ExpandedArraysView: View {
    
    @Environment(DataStore.self) private var store
    
    private let shape = RoundedRectangle(cornerRadius: 32, style: .continuous)
    
    var body: some View {
        
        VStack(alignment: .leading, spacing: 22) {
            
        
            
            HStack {
                Text("Arrays I")
                    .font(.title)
                    .bold()
                
                Spacer()
                
                Image(systemName: "square.grid.3x2.fill")
                    .font(.title2)
                    .foregroundStyle(.accent)
//                Image(systemName: "square.grid.3x2")
//                    .foregroundColor(.orange)
            }
            
            Text("Master dynamic arrays, memory layout and static array techniques.")
                .font(.headline)
                .foregroundStyle(.secondary)
            
            
            
            Button {
                
            } label: {
                HStack(spacing: 10) {
                    //Image(systemName: "play.fill")
                    Text("Mark as Complete")
                        
                }
                .font(.headline.bold())
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(
                    RoundedRectangle(cornerRadius: 22)
                        .fill(.background)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 22)
                        .stroke(Color(.separator))
                )
            }
            
            Divider()
            
            Text("Community Picks")
                .font(.title3.bold())
                .foregroundStyle(.secondary)
            
            
            VStack(spacing: 14) {
                
                ForEach(store.resources.prefix(3)) { resource in
                    
                    NavigationLink {
                        ResourceOverviewView(resource: resource)
                    } label: {
                        ResourceRow(resource: resource)
                    }
                    .buttonStyle(.plain)
                }
            }
            
           
            
            NavigationLink(destination: ExploreResourcesView()) {
                HStack {
                    Spacer()
                    Text("Explore More Resources")
                        .font(.headline)
                        .foregroundStyle(.orange)
                    Spacer()
                }
                .padding(.vertical, 16)
            }
            .buttonStyle(.plain)
        }
        .padding(24)
        .frame(maxWidth: 420)
        .background(shape.fill(.clear))
        .overlay(
            shape.stroke(Color.orange, lineWidth: 2)
                .allowsHitTesting(false)
        )
    }
}

#Preview {
    NavigationStack {
        ScrollView {
            ExpandedArraysView()
                .padding()
                .environment(DataStore())
        }
       
    }
}
