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

    @GestureState private var dragOffset: CGSize = .zero
    @State private var isDragging = false
    @State private var selectionState: TextBoxSelectionState = .deselected

    var isFocused: Bool { focusedBox == textBox.id }

    // Handle positions: corners + midpoints
    private let handleSize: CGFloat = 10

    var body: some View {
        ZStack {
            // MARK: Text Editor Content
            RichTextEditor(
                attributedText: $textBox.attributedText,
                alignment: $textBox.alignment,
                isFocused: $isTextFocused,
                selectedRange: $selectedRange,
                command: $pendingCommand
            )
            .frame(width: textBox.size.width, height: textBox.size.height)
            .padding(4)
            // Subtle glass background only in editing state
            .background {
                if selectionState == .editing {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(.clear)
                        .glassEffect(.clear.interactive(), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
            }
            // Accent outline when selected or editing
            .overlay {
                if selectionState == .selected || selectionState == .editing {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(Color.accentColor.opacity(0.8), lineWidth: selectionState == .selected ? 1.5 : 1)
                }
            }

            // MARK: Selection Handles (only in selected state)
            if selectionState == .selected {
                ForEach(handlePositions, id: \.name) { handle in
                    Circle()
                        .fill(Color.white)
                        .overlay(
                            Circle()
                                .strokeBorder(Color.accentColor, lineWidth: 1.5)
                        )
                        .frame(width: handleSize, height: handleSize)
                        .shadow(color: Color.black.opacity(0.2), radius: 2, y: 1)
                        .offset(x: handle.offset.width, y: handle.offset.height)
                        .gesture(
                            DragGesture()
                                .onChanged { value in
                                    resizeTextBox(handle: handle.name, translation: value.translation)
                                }
                        )
                }
            }
        }
        .position(
            x: textBox.position.x + dragOffset.width,
            y: textBox.position.y + dragOffset.height
        )
        // MARK: Drag to move (only when not editing)
        .gesture(
            selectionState != .editing ?
            DragGesture()
                .updating($dragOffset) { value, state, _ in
                    state = value.translation
                }
                .onEnded { value in
                    textBox.position.x += value.translation.width
                    textBox.position.y += value.translation.height
                }
            : nil
        )
        // MARK: Double-tap → editing
        .simultaneousGesture(
            TapGesture(count: 2)
                .onEnded {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectionState = .editing
                        focusedBox = textBox.id
                        isTextFocused = true
                    }
                }
        )
        // MARK: Single tap → select / enter editing if already selected
        .simultaneousGesture(
            TapGesture()
                .onEnded {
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
                            break // Already editing, let text view handle tap
                        }
                    }
                }
        )
        // MARK: Formatting Toolbar (only in editing state)
        .overlay(alignment: .top) {
            if selectionState == .editing && isTextFocused {
                TextFormattingToolbar(command: $pendingCommand, alignment: $textBox.alignment)
                    .offset(y: -56)
                    .transition(.opacity.combined(with: .scale(scale: 0.9, anchor: .bottom)))
            }
        }
        // MARK: Sync focus state
        .onChange(of: isFocused) { oldValue, newValue in
            withAnimation(.easeInOut(duration: 0.2)) {
                if newValue {
                    if selectionState == .deselected {
                        selectionState = .selected
                    }
                    isTextFocused = selectionState == .editing
                } else {
                    selectionState = .deselected
                    isTextFocused = false
                }
            }
        }
    }

    // MARK: - Handle Positions

    private struct HandleInfo {
        let name: String
        let offset: CGSize
    }

    private var handlePositions: [HandleInfo] {
        let w = textBox.size.width / 2 + 4  // account for padding
        let h = textBox.size.height / 2 + 4
        return [
            // Corners
            HandleInfo(name: "topLeft",     offset: CGSize(width: -w, height: -h)),
            HandleInfo(name: "topRight",    offset: CGSize(width:  w, height: -h)),
            HandleInfo(name: "bottomLeft",  offset: CGSize(width: -w, height:  h)),
            HandleInfo(name: "bottomRight", offset: CGSize(width:  w, height:  h)),
            // Midpoints
            HandleInfo(name: "topCenter",    offset: CGSize(width:  0, height: -h)),
            HandleInfo(name: "bottomCenter", offset: CGSize(width:  0, height:  h)),
            HandleInfo(name: "middleLeft",   offset: CGSize(width: -w, height:  0)),
            HandleInfo(name: "middleRight",  offset: CGSize(width:  w, height:  0)),
        ]
    }

    // MARK: - Resize Logic

    private func resizeTextBox(handle: String, translation: CGSize) {
        let minW: CGFloat = 80
        let minH: CGFloat = 40

        switch handle {
        case "topLeft":
            textBox.size.width  = max(minW, textBox.size.width  - translation.width)
            textBox.size.height = max(minH, textBox.size.height - translation.height)
        case "topRight":
            textBox.size.width  = max(minW, textBox.size.width  + translation.width)
            textBox.size.height = max(minH, textBox.size.height - translation.height)
        case "bottomLeft":
            textBox.size.width  = max(minW, textBox.size.width  - translation.width)
            textBox.size.height = max(minH, textBox.size.height + translation.height)
        case "bottomRight":
            textBox.size.width  = max(minW, textBox.size.width  + translation.width)
            textBox.size.height = max(minH, textBox.size.height + translation.height)
        case "topCenter":
            textBox.size.height = max(minH, textBox.size.height - translation.height)
        case "bottomCenter":
            textBox.size.height = max(minH, textBox.size.height + translation.height)
        case "middleLeft":
            textBox.size.width  = max(minW, textBox.size.width  - translation.width)
        case "middleRight":
            textBox.size.width  = max(minW, textBox.size.width  + translation.width)
        default:
            break
        }
    }
}
