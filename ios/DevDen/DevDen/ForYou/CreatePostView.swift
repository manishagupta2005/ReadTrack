//
//  CreatePostView.swift
//  DevDen
//
//  Created by Admin on 16/02/26.
//

import SwiftUI
import PhotosUI

struct CreatePostView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(DataStore.self) private var dataStore
    
    @State private var title: String = ""
    @State private var bodyText: String = ""
    @State private var selectedCommunityId: UUID?
    @State private var selectedItems: [PhotosPickerItem] = []
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                
                Menu {
                    Button {
                        selectedCommunityId = nil
                    } label: {
                        Label("Select a Community", systemImage: "network")
                    }

                    Divider()

                    ForEach(dataStore.communities) { community in
                        Button {
                            selectedCommunityId = community.id
                        } label: {
                            Label(community.name, systemImage: "network")
                        }
                    }
                } label: {
                    Label {
                        Text(selectedCommunityId == nil
                             ? "Select a Community"
                             : dataStore.communities.first(where: { $0.id == selectedCommunityId })?.name ?? "Select a Community"
                        )
                        .font(.subheadline)
                    } icon: {
                        Image(systemName: "network")
                    }
                }
                .buttonStyle(.glass)
                .padding(.horizontal)
                .padding(.top, 10)
                   
                TextField("", text: $title, prompt: Text("Title"))
                    .font(.largeTitle.bold())
                    .padding(.horizontal)
                
                Button { } label: {
                    Text("Add Tags (optional)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(.vertical, 6)
                        .padding(.horizontal, 12)
                }
                .buttonStyle(.glass)
                .padding(.horizontal)
                
                ZStack(alignment: .topLeading) {
                    if bodyText.isEmpty {
                        Text("Start writing here")
                            .font(.subheadline)
                            .foregroundStyle(.secondary.opacity(0.8))
                            .padding(.top, 8)
                            .padding(.leading, 5)
                    }
                    TextEditor(text: $bodyText)
                        .scrollContentBackground(.hidden)
                        .frame(minHeight: 300)
                }
                .padding(.horizontal)
            }
        }
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button { dismiss() } label: {
                    Image(systemName: "xmark")
                }
            }
            
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    
                } label: {
                    Text("Post")
                }
                .buttonStyle(.glassProminent)
            }
            
            ToolbarItemGroup(placement: .bottomBar) {
                Button {
                    
                } label: {
                    Image(systemName: "link")
                }
                
                PhotosPicker(
                    selection: $selectedItems,
                    maxSelectionCount: 3,
                    matching: .images
                ) {
                    Image(systemName: "photo")
                }
                
                Spacer()
                
                Button {
                    
                } label: {
                    Image(systemName: "square.and.pencil")
                }
            }
        }
    }
}

#Preview {
    CreatePostView()
        .environment(DataStore())
}
