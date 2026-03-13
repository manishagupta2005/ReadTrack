//
//  CanvasHomeView.swift
//  DevDen
//
//  Created by Kartik Kaushik on 10/03/26.
//

import SwiftUI

struct CanvasHomeView: View {
    @State private var isInCanvas: Bool = false
    @State private var searchText: String = ""
    var body: some View {
        ScrollView(.vertical) {
            GlassSearchBar(text: $searchText)
                .padding(.horizontal)
        }
        .navigationTitle("Canvas")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink {
                    CanvasView()
                        .onAppear { isInCanvas = true }
                        .onDisappear { isInCanvas = false }
                } label: {
                    Image(systemName: "square.and.pencil")
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    
                } label: {
                    Image(systemName: "ellipsis")
                }
            }
        }
    }
}
