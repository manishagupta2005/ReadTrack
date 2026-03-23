//
//  TextFormattingToolbar.swift
//  DevDen
//
//  Created by Kartik Kaushik on 16/02/26.
//

import Foundation
import SwiftUI

// MARK: - Formatting Toolbar
struct TextFormattingToolbar: View {
    @Binding var command: FormattingCommand?
    @Binding var alignment: TextAlignment
    @State private var showColorPicker = false

    var body: some View {
        HStack(spacing: 8) {
            // MARK: Font Size Controls
            Button(action: { command = .decreaseFontSize }) {
                Image(systemName: "textformat.size.smaller")
            }
            Button(action: { command = .increaseFontSize }) {
                Image(systemName: "textformat.size.larger")
            }

            Divider()

            // MARK: Text Style
            Button(action: { command = .toggleBold }) {
                Image(systemName: "bold")
            }
            Button(action: { command = .toggleItalic }) {
                Image(systemName: "italic")
            }
            Button(action: { command = .toggleUnderline }) {
                Image(systemName: "underline")
            }

            Divider()

            // MARK: Alignment Menu
            Menu {
                Button(action: { alignment = .leading; command = .alignLeft }) {
                    Label("Left", systemImage: "text.alignleft")
                }
                Button(action: { alignment = .center; command = .alignCenter }) {
                    Label("Center", systemImage: "text.aligncenter")
                }
                Button(action: { alignment = .trailing; command = .alignRight }) {
                    Label("Right", systemImage: "text.alignright")
                }
            } label: {
                Image(systemName: "text.alignleft")
            }

            Divider()

            // MARK: Lists Menu
            Menu {
                Button(action: { command = .bullets }) {
                    Label("Bullets", systemImage: "list.bullet")
                }
                Button(action: { command = .numbered }) {
                    Label("Numbered", systemImage: "list.number")
                }
            } label: {
                Image(systemName: "list.bullet")
            }

            Divider()

            // MARK: Text Color
            Button(action: { showColorPicker = true }) {
                Image(systemName: "paintpalette")
            }

            Spacer()
        }
        .font(.callout)
        .buttonStyle(.plain)
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .confirmationDialog(
            "Text Color",
            isPresented: $showColorPicker,
            actions: {
                Button("Black") { command = .textColor }
                Button("Red") { command = .textColor }
                Button("Blue") { command = .textColor }
                Button("Green") { command = .textColor }
                Button("Cancel", role: .cancel) { }
            }
        )
    }
}
