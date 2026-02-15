//
//  CanvasView.swift
//  DevDen
//
//  Created by Kartik Kaushik on 10/02/26.
//

import SwiftUI
import PencilKit

struct CanvasView: View {
    // MARK: Declarations
    
    // TopBarView Checkmark
    @State private var isTopBarCheckVisible = false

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
                .onTapGesture {
                    // Deselect text boxes when tapping canvas
                    if isTextBoxMode {
                        focusedTextBoxId = nil
                    }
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

                // Text boxes overlay
                if isTextBoxMode {
                    ForEach($textBoxes) { $box in
                        TextBoxView(
                            textBox: $box,
                            focusedBox: $focusedTextBoxId
                        )
                    }
                    .transition(.opacity)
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
                        .padding(.bottom, 30)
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
                VStack {
                    TopBarView(isCheckVisible: $isTopBarCheckVisible)
                        .padding(.top, 50)
                    Spacer()
                }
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
