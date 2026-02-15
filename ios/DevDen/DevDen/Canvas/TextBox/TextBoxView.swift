//
//  TextBoxView.swift
//  DevDen
//
//  Created by Kartik Kaushik on 13/02/26.
//

import SwiftUI
import UIKit

// MARK: - Local helpers for formatting
private extension AttributedString {
    mutating func toggleBold(defaultSize: CGFloat = 16) {
        // Use InlinePresentationIntent to detect bold state across runs
        var hasBold = false
        for run in runs {
            if let intents = run.inlinePresentationIntent, intents.contains(.stronglyEmphasized) {
                hasBold = true
                break
            }
        }
        if hasBold {
            // Clear bold: reset font weight and remove strong emphasis intent
            var container = AttributeContainer()
            container.font = .system(size: defaultSize)
            container.inlinePresentationIntent = nil
            self.setAttributes(container)
        } else {
            // Apply bold: set bold font and strong emphasis intent
            var container = AttributeContainer()
            container.font = .system(size: defaultSize, weight: .bold)
            container.inlinePresentationIntent = .stronglyEmphasized
            self.mergeAttributes(container)
        }
    }

    mutating func toggleItalic(defaultSize: CGFloat = 16) {
        // Use InlinePresentationIntent to detect italic state across runs
        var hasItalic = false
        for run in runs {
            if let intents = run.inlinePresentationIntent, intents.contains(.emphasized) {
                hasItalic = true
                break
            }
        }
        if hasItalic {
            // Clear italic: reset font and remove emphasis intent
            var container = AttributeContainer()
            container.font = .system(size: defaultSize)
            container.inlinePresentationIntent = nil
            self.setAttributes(container)
        } else {
            // Apply italic: use italic font and emphasis intent
            var container = AttributeContainer()
            container.font = .system(size: defaultSize).italic()
            container.inlinePresentationIntent = .emphasized
            self.mergeAttributes(container)
        }
    }

    mutating func toggleUnderline() {
        // If any underline exists, clear; else apply single underline to all
        var hasUnderline = false
        for run in runs { if run.underlineStyle != nil { hasUnderline = true; break } }
        if hasUnderline {
            var container = AttributeContainer()
            container.underlineStyle = nil
            self.setAttributes(container)
        } else {
            var container = AttributeContainer()
            container.underlineStyle = .single
            self.mergeAttributes(container)
        }
    }

    mutating func applyBullet() {
        let string = String(characters)
        let lines = string.split(separator: "\n", omittingEmptySubsequences: false)
        let bulleted = lines.map { line in
            let trimmed = String(line)
            return trimmed.isEmpty ? "" : "• \(trimmed)"
        }.joined(separator: "\n")
        self = AttributedString(bulleted)
    }

    mutating func applyNumberedList() {
        let string = String(characters)
        let lines = string.split(separator: "\n", omittingEmptySubsequences: false)
        var index = 1
        let numbered = lines.map { line -> String in
            let trimmed = String(line)
            defer { index += 1 }
            return trimmed.isEmpty ? "" : "\(index). \(trimmed)"
        }.joined(separator: "\n")
        self = AttributedString(numbered)
    }
}

// MARK: - Formatting Toolbar
struct TextFormattingToolbar: View {
    @Binding var textBox: CanvasTextBox

    var body: some View {
        HStack(spacing: 12) {
            Button {
                textBox.attributedText.toggleBold()
            } label: {
                Text("B").bold()
            }
            Button {
                textBox.attributedText.toggleItalic()
            } label: {
                Text("I").italic()
            }
            Button {
                textBox.attributedText.toggleUnderline()
            } label: {
                Text("U").underline(true)
            }
            Divider().frame(height: 16)
            Menu {
                Button("Left") { textBox.alignment = .leading }
                Button("Center") { textBox.alignment = .center }
                Button("Right") { textBox.alignment = .trailing }
            } label: {
                Image(systemName: "text.alignleft")
            }
            Menu {
                Button("Bullets") { textBox.attributedText.applyBullet() }
                Button("Numbered") { textBox.attributedText.applyNumberedList() }
            } label: {
                Image(systemName: "list.bullet")
            }
        }
        .padding(8)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .shadow(radius: 2)
    }
}

// MARK: - TextBoxView
struct TextBoxView: View {
    @Binding var textBox: CanvasTextBox
    @FocusState private var isFocused: Bool

    // Local gesture state
    @State private var dragStart: CGPoint? = nil
    @State private var boxStart: CGPoint = .zero

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            // Editor
            TextEditor(text: $textBox.attributedText)
                .focused($isFocused)
                .padding(8)
                .frame(width: max(60, textBox.size.width), height: max(40, textBox.size.height))
                .background(Color(.systemBackground).opacity(0.001)) // keep hit-testing without visible fill
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(isFocused ? Color.orange : Color.clear, lineWidth: 2)
                )
                .multilineTextAlignment(textBox.alignment)
                .onTapGesture { isFocused = true }

            // Resize handle
            Rectangle()
                .fill(Color.gray.opacity(0.5))
                .frame(width: 18, height: 18)
                .cornerRadius(3)
                .padding(4)
                .gesture(
                    DragGesture()
                        .onChanged { value in
                            textBox.size.width = max(60, textBox.size.width + value.translation.width)
                            textBox.size.height = max(40, textBox.size.height + value.translation.height)
                        }
                )
        }
        .position(textBox.position)
        .gesture(
            DragGesture()
                .onChanged { value in
                    if dragStart == nil {
                        dragStart = value.startLocation
                        boxStart = textBox.position
                    }
                    let dx = value.translation.width
                    let dy = value.translation.height
                    textBox.position = CGPoint(x: boxStart.x + dx, y: boxStart.y + dy)
                }
                .onEnded { _ in
                    dragStart = nil
                }
        )
        .overlay(alignment: .topLeading) {
            if isFocused {
                TextFormattingToolbar(textBox: $textBox)
                    .offset(x: 0, y: -44)
            }
        }
    }
}

// MARK: - Preview
#Preview {
    struct Demo: View {
        @State private var box = CanvasTextBox(
            attributedText: AttributedString("Type here..."),
            position: CGPoint(x: 180, y: 200),
            size: CGSize(width: 220, height: 120),
            alignment: .leading
        )
        
        var body: some View {
            ZStack {
                Color(.systemGray6).ignoresSafeArea()
                TextBoxView(textBox: $box)
            }
        }
    }
    return Demo()
}

