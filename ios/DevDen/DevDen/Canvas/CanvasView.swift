//
//  CanvasView.swift
//  DevDen
//
//  Created by Kartik Kaushik on 10/02/26.
//

import PencilKit
import SwiftUI

struct CanvasView: View {
    // MARK: Declarations

    // TopBarView Checkmark
    @State private var isTopBarCheckVisible = false
    // @Binding var isCheckVisible: Bool


    // BottomBarView
    @State private var isScribbleMode: Bool = false
    @State private var isCheckVisible: Bool = false
    @State private var isTextBoxMode: Bool = false
    @State private var isSnippetMode: Bool = false
    @State private var isElementsMode: Bool = false
    @State private var isSessionChatMode: Bool = false

    // Text boxes
    @State private var textBoxes: [CanvasTextBox] = []
    @FocusState private var focusedTextBoxId: UUID?

    // Code snippets
    @State private var codeSnippets: [CanvasCodeSnippet] = []
    @State private var canvasSize: CGSize = .zero
    @State private var offset = CGSize.zero
    @State private var scale: CGFloat = 1.0
    @State private var lastScale: CGFloat = 1.0

    // Scribble
    @State private var canvasView: PKCanvasView = PKCanvasView()
    private var toolPicker: PKToolPicker = PKToolPicker()
    private var colorScheme: ColorScheme = .dark

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // MARK: Infinite Canvas Background
                InfiniteCanvasView(
                    offset: $offset,
                    scale: $scale,
                    lastScale: $lastScale
                )
                .sheet(isPresented: $isSnippetMode) {
                    SnippetHighlightingView { code in
                        let center = CGPoint(
                            x: canvasSize.width / 2,
                            y: canvasSize.height / 2
                        )
                        codeSnippets.append(
                            CanvasCodeSnippet(code: code, position: center)
                        )
                    }
                }
                .onTapGesture {
                    // Deselect text boxes when tapping canvas
                    focusedTextBoxId = nil
                }

                // Scribble overlay
                if isScribbleMode {
                    ScribbleView(
                        canvasView: $canvasView,
                        toolPicker: toolPicker,
                        colorScheme: colorScheme
                    )
                    .transition(.opacity)
                    .padding(.horizontal)
                }

                // Text boxes always visible on canvas
                ForEach($textBoxes) { $box in
                    TextBoxView(
                        textBox: $box,
                        focusedBox: $focusedTextBoxId
                    )
                }

                // Code snippet boxes on canvas
                ForEach(codeSnippets) { snippet in
                    CodeSnippetBoxView(snippet: snippet)
                }

                // MARK: Floating Bottom Bar
                VStack {
                    Spacer()
                    if !isTopBarCheckVisible {
                        BottomBarView(
                            isCheckVisible: $isCheckVisible,
                            isScribbleMode: $isScribbleMode,
                            isTextBoxMode: $isTextBoxMode,
                            isSnippetMode: $isSnippetMode,
                            isElementsMode: $isElementsMode,
                            isSessionChatMode: $isSessionChatMode
                        )
//                        .padding(.bottom, 30)
                        .transition(
                            .move(edge: .bottom).combined(with: .opacity)
                        )
                    }
                }

                // rn it is a point of debate wether I should show bottom bar in editing window of textbox or not, IG not but then what?
                //                VStack {
                //                    Spacer()
                //                    if isTextBoxMode {
                //                        BottomBarView(
                //                            isCheckVisible: $isCheckVisible,
                //                            isScribbleMode: $isScribbleMode,
                //                            isTextBoxMode: $isTextBoxMode,
                //                            isSnippetMode: $isSnippetMode,
                //                            isElementsMode: $isElementsMode,
                //                            isSessionChatMode: $isSessionChatMode
                //                        )
                //                        .padding(.bottom, 30)
                //                        .transition(
                //                            .move(edge: .bottom).combined(with: .opacity)
                //                        )
                //                    }
                //                }

                // MARK: Floating Top Bar
//                VStack {
//                    TopBarView(isCheckVisible: $isTopBarCheckVisible)
////                        .padding(.top, 50)
//                    Spacer()
//                }
            }
            .ignoresSafeArea()
            .onAppear {
                canvasSize = geo.size
            }
            .onChange(of: geo.size) { _, newSize in
                canvasSize = newSize
            }
        }
        .onChange(of: isTopBarCheckVisible) { _, newValue in
            if !newValue {
                isScribbleMode = false
                isTextBoxMode = false
            }
        }
        .onChange(of: isScribbleMode) { _, newValue in
            isTopBarCheckVisible = newValue
            if newValue {
                isTextBoxMode = false
            }
        }
        .onChange(of: isSnippetMode) { _, newValue in
            isTopBarCheckVisible = newValue
            if newValue {
                isTextBoxMode = false
            }
        }
        .onChange(of: isTextBoxMode) { _, newValue in
            isTopBarCheckVisible = newValue
            if newValue {
                isScribbleMode = false
                // Add a new text box in the center of the screen
                if canvasSize != .zero {
                    addNewTextBox(in: canvasSize)
                }
            } else {
                // Clear focus when exiting text box mode
                focusedTextBoxId = nil
            }
        }
        .toolbar {
//            ToolbarItem(placement: .topBarLeading) {
//                // Leading content (aligns with back button area)
////                YourLeadingControlsView()
//            }
            ToolbarItem(placement: .topBarTrailing) {
                //                TopBarView(isCheckVisible: $isCheckVisible)
                Button {
                    print("undo")
                } label: {
                    Image(systemName: "arrow.uturn.backward").font(.title3)
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    print("redo")
                } label: {
                    Image(systemName: "arrow.uturn.forward").font(.title3)
                }
                .disabled(true)
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    print("more")
                } label: {
                    Image(systemName: "ellipsis").font(.title3)
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                if isCheckVisible {
                    
                    Button {
                        isCheckVisible.toggle()
                    } label: {
                        Image(systemName: "checkmark")
                            .font(.title3)
                            .frame(width: 24, height: 34)
                            .contentShape(Circle())
                    }
                    .buttonStyle(.glassProminent)
                    .tint(.accent)
                }
            }
        }
        .toolbar(.hidden, for: .tabBar)
    }

    private func addNewTextBox(in size: CGSize) {
        let center = CGPoint(
            x: size.width / 2,
            y: size.height / 2
        )

        let newBox = CanvasTextBox(
            attributedText: AttributedString("Text"),
            position: center,
            size: CGSize(width: 200, height: 100),
            alignment: .leading
        )

        textBoxes.append(newBox)
        focusedTextBoxId = newBox.id
    }
}

#Preview {
    CanvasView()
}
