//
//  CanvasView.swift
//  DevDen
//
//  Created by Kartik Kaushik on 10/02/26.
//

import PencilKit
import SwiftUI

// MARK: - Canvas Snapshot (Undo/Redo)
struct CanvasSnapshot {
    var textBoxes: [CanvasTextBox]
    var codeSnippets: [CanvasCodeSnippet]
    var canvasElements: [CanvasElement]
    var scribbleData: Data?
}

struct CanvasView: View {

    // MARK: State
    @State private var transform = CanvasTransformState()

    @State private var isTopBarCheckVisible = false
    @State private var isScribbleMode: Bool = false
    @State private var isCheckVisible: Bool = false
    @State private var isTextBoxMode: Bool = false
    @State private var isSnippetMode: Bool = false
    @State private var isElementsMode: Bool = false
    @State private var isSessionChatMode: Bool = false

    @State private var textBoxes: [CanvasTextBox] = []
    @FocusState private var focusedTextBoxId: UUID?
    @State private var codeSnippets: [CanvasCodeSnippet] = []
    @State private var canvasElements: [CanvasElement] = []
    @State private var canvasSize: CGSize = .zero
    
    // History
    @State private var undoStack: [CanvasSnapshot] = []
    @State private var redoStack: [CanvasSnapshot] = []

    // Scribble
    @State private var canvasView: PKCanvasView = PKCanvasView()
    @State private var scribbleData: Data? = nil
    private var toolPicker: PKToolPicker = PKToolPicker()

    @Environment(\.colorScheme) private var colorScheme

    private var isEditing: Bool {
        isScribbleMode || isTextBoxMode || isSnippetMode
    }
    var body: some View {
        GeometryReader { geo in
            ZStack {

                // MARK: Grid + Pan/Zoom
                InfiniteCanvasView(
                    transform: transform,
                    isEditingMode: isEditing,
                    onTap: { 
                        focusedTextBoxId = nil 
                    }
                )

                // MARK: Scribble Layer
                if isScribbleMode || scribbleData != nil {
                    ScribbleView(
                        canvasView: $canvasView,
                        toolPicker: toolPicker,
                        colorScheme: colorScheme,
                        scribbleData: $scribbleData,
                        isScribbleMode: isScribbleMode,
                        transform: transform,
                        onStrokeBegan: {
                            saveSnapshot()
                        }
                    )
                    .scaleEffect(transform.scale, anchor: .topLeading)
                    .offset(transform.offset)
                    .transition(.opacity)
                    .allowsHitTesting(isScribbleMode)
                    .opacity(isScribbleMode ? 1.0 : 0.6)
                }

                // MARK: Text Boxes
                ForEach($textBoxes) { $box in
                    TextBoxView(
                        textBox: $box,
                        focusedBox: $focusedTextBoxId
                    )
                    .scaleEffect(transform.scale, anchor: .topLeading)
                    .offset(transform.offset)
                    .opacity(isScribbleMode ? 0.4 : 1.0)
                    .allowsHitTesting(!isScribbleMode)
                }

                // MARK: Code Snippets
                ForEach(codeSnippets) { snippet in
                    CodeSnippetBoxView(snippet: snippet)
                        .scaleEffect(transform.scale, anchor: .topLeading)
                        .offset(transform.offset)
                        .opacity(isScribbleMode ? 0.4 : 1.0)
                        .allowsHitTesting(!isScribbleMode)
                }

                // MARK: Shapes / Elements
                ForEach($canvasElements) { $element in
                    ShapeElementView(
                        element: $element,
                        focusedBox: $focusedTextBoxId
                    )
                    .scaleEffect(transform.scale, anchor: .topLeading)
                    .offset(transform.offset)
                    .opacity(isScribbleMode ? 0.4 : 1.0)
                    .allowsHitTesting(!isScribbleMode)
                }
            }
            .ignoresSafeArea()
            .onAppear { canvasSize = geo.size }
            .onChange(of: geo.size) { _, newSize in canvasSize = newSize }
            .sheet(isPresented: $isSnippetMode) {
                SnippetHighlightingView { code in
                    saveSnapshot()
                    codeSnippets.append(
                        CanvasCodeSnippet(
                            code: code,
                            position: transform.canvasCenter(in: canvasSize)
                        )
                    )
                }
            }
            .sheet(isPresented: $isElementsMode) {
                ElementsSheetView { shapeType in
                    saveSnapshot()
                    isElementsMode = false
                    
                    let newContent = ShapeContent(
                        shapeType: shapeType,
                        fillColor: "#FFFFFF",
                        strokeColor: "#000000",
                        strokeWidth: 2,
                        opacity: 1.0,
                        label: nil
                    )
                    
                    let newElement = CanvasElement(
                        id: UUID(),
                        canvasId: UUID(),
                        type: .shape,
                        position: transform.canvasCenter(in: canvasSize),
                        size: CGSize(width: 100, height: 100),
                        zIndex: 0,
                        isLocked: false,
                        createdBy: UUID(),
                        createdAt: Date(),
                        content: .shape(newContent)
                    )
                    
                    canvasElements.append(newElement)
                    focusedTextBoxId = newElement.id
                }
            }
        }

        // MARK: Mode observers
        .onChange(of: isTopBarCheckVisible) { _, newValue in
            if !newValue { resetAllModes() }
        }
        .onChange(of: isScribbleMode) { _, newValue in
            isTopBarCheckVisible = newValue
            if newValue { isTextBoxMode = false }
        }
        .onChange(of: isSnippetMode) { _, newValue in
            isTopBarCheckVisible = newValue
            if newValue { isTextBoxMode = false }
        }
        .onChange(of: isElementsMode) { _, newValue in
            isTopBarCheckVisible = newValue
            if newValue { 
                isTextBoxMode = false 
                isScribbleMode = false
                isSnippetMode = false
            }
        }
        .onChange(of: isTextBoxMode) { _, newValue in
            isTopBarCheckVisible = newValue
            if newValue {
                isScribbleMode = false
                if canvasSize != .zero { addNewTextBox() }
            } else {
                focusedTextBoxId = nil
            }
        }
        // When tapping canvas (focusedTextBoxId = nil), dismiss keyboard and exit editing
        .onChange(of: focusedTextBoxId) { _, newValue in
            if newValue == nil && !isTextBoxMode {
                isCheckVisible = false
            }
        }

        .toolbar { topBarItems }
        .toolbar { bottomBarItems }
        .toolbar(isCheckVisible ? .hidden : .visible, for: .bottomBar)
        .toolbar(.hidden, for: .tabBar)
    }

    // MARK: Helpers
    private func saveSnapshot() {
        let snapshot = CanvasSnapshot(
            textBoxes: textBoxes,
            codeSnippets: codeSnippets,
            canvasElements: canvasElements,
            scribbleData: scribbleData
        )
        undoStack.append(snapshot)
        redoStack.removeAll()
    }

    private func addNewTextBox() {
        saveSnapshot()
        let box = CanvasTextBox(
            attributedText: AttributedString("Text"),
            position: transform.canvasCenter(in: canvasSize),
            size: CGSize(width: 200, height: 100),
            alignment: .leading
        )
        textBoxes.append(box)
        focusedTextBoxId = box.id
    }

    private func resetAllModes() {
        isCheckVisible = false
        isTopBarCheckVisible = false
        isScribbleMode = false
        isTextBoxMode = false
        isSnippetMode = false
        isElementsMode = false
        focusedTextBoxId = nil
        toolPicker.setVisible(false, forFirstResponder: canvasView)
        canvasView.resignFirstResponder()
        // Dismiss keyboard from any active text view
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }

    private func undo() {
        guard let previous = undoStack.popLast() else { return }
        let current = CanvasSnapshot(
            textBoxes: textBoxes,
            codeSnippets: codeSnippets,
            canvasElements: canvasElements,
            scribbleData: scribbleData
        )
        redoStack.append(current)

        textBoxes = previous.textBoxes
        codeSnippets = previous.codeSnippets
        canvasElements = previous.canvasElements
        scribbleData = previous.scribbleData
        
        resetAllModes()
    }

    private func redo() {
        guard let next = redoStack.popLast() else { return }
        let current = CanvasSnapshot(
            textBoxes: textBoxes,
            codeSnippets: codeSnippets,
            canvasElements: canvasElements,
            scribbleData: scribbleData
        )
        undoStack.append(current)

        textBoxes = next.textBoxes
        codeSnippets = next.codeSnippets
        canvasElements = next.canvasElements
        scribbleData = next.scribbleData
        
        resetAllModes()
    }

    // MARK: Top Bar
    @ToolbarContentBuilder
    private var topBarItems: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Button {
                if isCheckVisible {
                    NotificationCenter.default.post(name: .undoTextEdits, object: nil)
                } else {
                    undo()
                }
            } label: {
                Image(systemName: "arrow.uturn.backward")
            }
            .disabled(!isCheckVisible && undoStack.isEmpty)
        }
        ToolbarItem(placement: .topBarTrailing) {
            Button {
                if isCheckVisible {
                    NotificationCenter.default.post(name: .redoTextEdits, object: nil)
                } else {
                    redo()
                }
            } label: {
                Image(systemName: "arrow.uturn.forward")
            }
            .disabled(!isCheckVisible && redoStack.isEmpty)
        }
        ToolbarItem(placement: .topBarTrailing) {
            Button {
            } label: {
                Image(systemName: "ellipsis")
            }
        }
        ToolbarItem(placement: .topBarTrailing) {
            if isCheckVisible {
                Button {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        resetAllModes()
                    }
                } label: {
                    Image(systemName: "checkmark")
                        .frame(width: 24, height: 34)
                        .contentShape(Circle())
                }
                .buttonStyle(.glassProminent)
                .tint(.accent)
            }
        }
    }

    // MARK: Bottom Bar
    @ToolbarContentBuilder
    private var bottomBarItems: some ToolbarContent {
        ToolbarItem(placement: .bottomBar) {
            HStack(spacing: 12) {
                Button {
                    isCheckVisible = true
                } label: {
                    Image(systemName: "apple.intelligence")
                }
                Button {
                    isCheckVisible = true
                    isTextBoxMode = true
                } label: {
                    Image(systemName: "character.textbox")
                }
                .tint(isTextBoxMode ? .accent : .primary)
                Button {
                    isCheckVisible = true
                    isSnippetMode = true
                } label: {
                    Image(systemName: "chevron.left.forwardslash.chevron.right")
                }
                .tint(isSnippetMode ? .accent : .primary)
                Button {
                    isCheckVisible = true
                    isElementsMode = true
                } label: {
                    Image(systemName: "square.on.circle")
                }
                .tint(isElementsMode ? .accent : .primary)
                Button {
                    isCheckVisible = true
                    isScribbleMode = true
                } label: {
                    Image(systemName: "pencil.and.scribble")
                }
                .tint(isScribbleMode ? .accent : .primary)
            }
            .padding(.horizontal, 5)
        }
        ToolbarItem(placement: .bottomBar) {
            Spacer().frame(minWidth: 60)
        }
        ToolbarItem(placement: .bottomBar) {
            Button {
                isCheckVisible = true
                isSessionChatMode = true
            } label: {
                Image(systemName: "message.badge.waveform")
            }
            .tint(isSessionChatMode ? .accent : .primary)
        }
    }
}

#Preview {
    CanvasView()
}
