//
//  CanvasView.swift
//  DevDen
//
//  Created by Kartik Kaushik on 10/02/26.
//

import SwiftUI

struct CanvasView: View {
    var body: some View {
//        NavigationStack {
            TopBarView()
                .padding(.top)
            BottomBarView()
                .padding(.bottom)
            
//        }
    }
}
struct TopBarView: View {
    var body: some View {
        Text("Main Content Area")
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button {
                        print("undo")
                    } label: {
                        Image(systemName: "arrow.uturn.backward")
                    }
                    Button {
                        print("redo")
                    } label: {
                        Image(systemName: "arrow.uturn.forward")
                    }
                    .disabled(true)
                    Button {
                        print("more options")
                    } label: {
                        Image(systemName: "ellipsis")
                    }
                }
            }
    }
}
struct BottomBarView: View {
    var body: some View {
        Text("Main Content Area")
            .toolbar {
                ToolbarItemGroup(placement: .bottomBar) {
                    Button {
                        print("Leading item tapped")
                    } label: {
                        Image(systemName: "apple.intelligence")
                    }
                    Button {
                        print("Character box tapped")
                    } label: {
                        Image(systemName: "character.textbox")
                    }
                    Button {
                        print("code snippet tapped")
                    } label: {
                        Image(
                            systemName:
                                "chevron.left.forwardslash.chevron.right"
                        )
                    }
                    Button {
                        print("elements tapped")
                    } label: {
                        Image(systemName: "square.on.circle")
                    }
                    Button {
                        print("Share tapped")
                    } label: {
                        Image(systemName: "pencil.and.scribble")
                    }
                    Button {
                        print("session tapped")
                    } label: {
                        Image(systemName: "message.badge.waveform")
                    }
                }
            }
    }
}

#Preview() {
    CanvasView()
}
