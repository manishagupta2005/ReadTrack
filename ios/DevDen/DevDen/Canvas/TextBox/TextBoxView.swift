//
//  TextBoxView.swift
//  DevDen
//
//  Created by Kartik Kaushik on 13/02/26.
//

import SwiftUI
import UIKit

// MARK: - Selection State
enum TextBoxSelectionState {
    case deselected
    case selected
    case editing
}

// MARK: - TextBoxView
struct TextBoxView: View {
    @Binding var textBox: CanvasTextBox
    @FocusState.Binding var focusedBox: UUID?
    @State private var selectedRange: NSRange = NSRange(location: 0, length: 0)
    @State private var pendingCommand: FormattingCommand? = nil
    @State private var isTextFocused: Bool = false
    @State private var contentHeight: CGFloat = 60
    @State private var contentWidth: CGFloat = 200
    
    @GestureState private var dragOffset: CGSize = .zero
    @State private var isDragging = false
    @State private var selectionState: TextBoxSelectionState = .deselected
    
    var isFocused: Bool { focusedBox == textBox.id }
    
    private let handleSize: CGFloat = 10
    private let cornerRadius: CGFloat = 12
    
    var body: some View {
        GeometryReader { geo in
            // derive available width from the parent container instead of UIScreen.main
            let availableWidth = geo.size.width - 32 // padding for margins
            let frameWidth: CGFloat = textBox.size.width
            let frameHeight: CGFloat = contentHeight + 8
            let positionX: CGFloat = textBox.position.x + dragOffset.width
            let positionY: CGFloat = textBox.position.y + dragOffset.height

            ZStack(alignment: .topLeading) {
                editorView
                if selectionState == .selected {
                    selectionHandles
                }
            }
            .frame(width: frameWidth, height: frameHeight)
            .position(x: positionX, y: positionY)
            .modifier(DragIfNotEditingModifier(isEditing: selectionState == .editing, onEnded: { translation in
                textBox.position.x += translation.width
                textBox.position.y += translation.height
            }))
            .simultaneousGesture(doubleTapToEdit)
            .simultaneousGesture(singleTapToSelectOrEdit)
            .onChange(of: isFocused) { oldValue, newValue in
                withAnimation(.easeInOut(duration: 0.2)) {
                    if newValue {
                        if selectionState == .deselected { selectionState = .selected }
                        isTextFocused = (selectionState == .editing)
                    } else {
                        selectionState = .deselected
                        isTextFocused = false
                    }
                }
            }
            .onChange(of: contentHeight) { oldValue, newValue in
                textBox.size.height = newValue + 8
            }
            .onChange(of: contentWidth) { oldValue, newValue in
                // Cap the width to the available width from geometry context
                if textBox.size.width < availableWidth {
                    textBox.size.width = min(newValue + 8, availableWidth)
                }
            }
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    TextFormattingToolbar(command: $pendingCommand, alignment: $textBox.alignment)
                }
            }
        }
    }
    
    // MARK: - Extracted Subviews & Gestures
    private var editorView: some View {
        let maxWidth: CGFloat = textBox.size.width - 8
        return RichTextEditor(
            attributedText: $textBox.attributedText,
            alignment: $textBox.alignment,
            isFocused: $isTextFocused,
            selectedRange: $selectedRange,
            command: $pendingCommand,
            contentHeight: $contentHeight,
//            contentWidth: $contentWidth,
            maxWidth: maxWidth
        )
        .padding(4)
        .background(backgroundView)
        .overlay(selectionOverlay)
    }
    
    private var backgroundView: some View {
        Group {
            if selectionState == .editing {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(Color.clear)
                    .glassEffect(.clear.interactive(), in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            }
        }
    }
    
    private var selectionOverlay: some View {
        Group {
            if selectionState == .selected || selectionState == .editing {
                let lineWidth: CGFloat = (selectionState == .selected) ? 1.5 : 1
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(Color.black.opacity(0.8), lineWidth: lineWidth)
            }
        }
    }
    
    private var selectionHandles: some View {
        ForEach(handlePositions, id: \.name) { handle in
            Circle()
                .fill(Color.white)
                .overlay(
                    Circle().strokeBorder(Color.accentColor, lineWidth: 1.5)
                )
                .frame(width: handleSize, height: handleSize)
                .shadow(color: Color.black.opacity(0.2), radius: 2, y: 1)
                .offset(x: handle.offset.width, y: handle.offset.height)
                .gesture(
                    DragGesture().onChanged { value in
                        resizeTextBox(handle: handle.name, translation: value.translation)
                    }
                )
        }
    }
    
    private var doubleTapToEdit: some Gesture {
        TapGesture(count: 2).onEnded {
            withAnimation(.easeInOut(duration: 0.2)) {
                selectionState = .editing
                focusedBox = textBox.id
                isTextFocused = true
            }
        }
    }
    
    private var singleTapToSelectOrEdit: some Gesture {
        TapGesture().onEnded {
            withAnimation(.easeInOut(duration: 0.2)) {
                switch selectionState {
                case .deselected:
                    selectionState = .selected
                    focusedBox = textBox.id
                case .selected:
                    selectionState = .editing
                    focusedBox = textBox.id
                    isTextFocused = true
                case .editing:
                    break
                }
            }
        }
    }
    
    // Modifier to conditionally apply drag gesture
    private struct DragIfNotEditingModifier: ViewModifier {
        let isEditing: Bool
        let onEnded: (CGSize) -> Void

        func body(content: Content) -> some View {
            if isEditing {
                content
            } else {
                content.gesture(
                    DragGesture()
                        .onEnded { value in onEnded(value.translation) }
//                        .updating(.constant(.zero)) { _, _, _ in }
                )
            }
        }
    }
    
    // MARK: - Handle Positions
    private struct HandleInfo {
        let name: String
        let offset: CGSize
    }
    
    private var handlePositions: [HandleInfo] {
        let w = textBox.size.width / 2 + 4
        let h = contentHeight / 2 + 4
        return [
            HandleInfo(name: "topLeft",     offset: CGSize(width: -w, height: -h)),
            HandleInfo(name: "topRight",    offset: CGSize(width:  w, height: -h)),
            HandleInfo(name: "bottomLeft",  offset: CGSize(width: -w, height:  h)),
            HandleInfo(name: "bottomRight", offset: CGSize(width:  w, height:  h)),
            HandleInfo(name: "middleLeft",   offset: CGSize(width: -w, height:  0)),
            HandleInfo(name: "middleRight",  offset: CGSize(width:  w, height:  0)),
        ]
    }
    
    // MARK: - Resize Logic
    private func resizeTextBox(handle: String, translation: CGSize) {
        let minW: CGFloat = 80
        
        switch handle {
        case "topLeft", "bottomLeft", "middleLeft":
            textBox.size.width = max(minW, textBox.size.width - translation.width)
        case "topRight", "bottomRight", "middleRight":
            textBox.size.width = max(minW, textBox.size.width + translation.width)
        default:
            break
        }
    }
}

