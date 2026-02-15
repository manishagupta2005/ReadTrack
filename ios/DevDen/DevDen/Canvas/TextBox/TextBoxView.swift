//
//  TextBoxView.swift
//  DevDen
//
//  Created by Kartik Kaushik on 13/02/26.
//

import SwiftUI
import UIKit


// MARK: - TextBoxView
struct TextBoxView: View {
    @Binding var textBox: CanvasTextBox
    @FocusState.Binding var focusedBox: UUID?
    @State private var selectedRange: NSRange = NSRange(location: 0, length: 0)
    @State private var pendingCommand: FormattingCommand? = nil
    @State private var isTextFocused: Bool = false
    
    @GestureState private var dragOffset: CGSize = .zero
    @State private var isDragging = false

    var isFocused: Bool { focusedBox == textBox.id }
    
    var body: some View {
        ZStack {
            // Main text editor
            RichTextEditor(
                attributedText: $textBox.attributedText,
                alignment: $textBox.alignment,
                isFocused: $isTextFocused,
                selectedRange: $selectedRange,
                command: $pendingCommand
            )
            .frame(width: textBox.size.width, height: textBox.size.height)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.white.opacity(isFocused ? 1.0 : 0.9))
                    
            )
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .strokeBorder(isFocused ? Color.blue : Color.gray.opacity(0.3), lineWidth: isFocused ? 2 : 1)
            )
            
            // Resize handle (bottom-right corner)
            if !isFocused {
                Circle()
                    .fill(Color.blue)
                    .frame(width: 12, height: 12)
                    .offset(x: textBox.size.width / 2 - 6, y: textBox.size.height / 2 - 6)
                    .gesture(
                        DragGesture()
                            .onChanged { value in
                                textBox.size.width = max(100, textBox.size.width + value.translation.width)
                                textBox.size.height = max(60, textBox.size.height + value.translation.height)
                            }
                    )
            }
        }
        .position(x: textBox.position.x + dragOffset.width,
                 y: textBox.position.y + dragOffset.height)
        .gesture(
            !isFocused ?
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
        .simultaneousGesture(
            TapGesture(count: 2)
                .onEnded {
                    focusedBox = textBox.id
                    isTextFocused = true
                }
        )
        .simultaneousGesture(
            TapGesture()
                .onEnded {
                    if !isFocused {
                        focusedBox = textBox.id
                        isTextFocused = true
                    }
                }
        )
        .overlay(alignment: .top) {
            if isFocused && isTextFocused {
                TextFormattingToolbar(command: $pendingCommand, alignment: $textBox.alignment)
                    .offset(y: -60)
            }
        }
        .onChange(of: isFocused) { oldValue, newValue in
            if newValue {
                isTextFocused = true
            } else {
                isTextFocused = false
            }
        }
    }
}
