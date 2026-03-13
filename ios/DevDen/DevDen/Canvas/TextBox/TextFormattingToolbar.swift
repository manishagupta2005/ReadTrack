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

    var body: some View {
        HStack(spacing: 6) {
            // MARK: Font Size Controls
            Group {
                Button { command = .decreaseFontSize } label: {
                    Image(systemName: "textformat.size.smaller")
                        .frame(width: 28, height: 28)
                }
                Button { command = .increaseFontSize } label: {
                    Image(systemName: "textformat.size.larger")
                        .frame(width: 28, height: 28)
                }
            }

            divider

            // MARK: Text Style
            Group {
                Button { command = .toggleBold } label: {
                    Image(systemName: "bold")
                        .frame(width: 28, height: 28)
                }
                Button { command = .toggleItalic } label: {
                    Image(systemName: "italic")
                        .frame(width: 28, height: 28)
                }
                Button { command = .toggleUnderline } label: {
                    Image(systemName: "underline")
                        .frame(width: 28, height: 28)
                }
            }

            divider

            // MARK: Alignment
            Group {
                Button { alignment = .leading; command = .alignLeft } label: {
                    Image(systemName: "text.alignleft")
                        .frame(width: 28, height: 28)
                }
                Button { alignment = .center; command = .alignCenter } label: {
                    Image(systemName: "text.aligncenter")
                        .frame(width: 28, height: 28)
                }
                Button { alignment = .trailing; command = .alignRight } label: {
                    Image(systemName: "text.alignright")
                        .frame(width: 28, height: 28)
                }
            }

            divider

            // MARK: Lists
            Group {
                Button { command = .bullets } label: {
                    Image(systemName: "list.bullet")
                        .frame(width: 28, height: 28)
                }
                Button { command = .numbered } label: {
                    Image(systemName: "list.number")
                        .frame(width: 28, height: 28)
                }
            }

            divider

            // MARK: Text Color
            Button { command = .textColor } label: {
                Image(systemName: "paintpalette")
                    .frame(width: 28, height: 28)
            }
        }
        .font(.callout)
        .buttonStyle(.plain)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)

        .glassEffect(.clear.interactive(), in: Capsule())
    }

    private var divider: some View {
        Rectangle()
            .fill(Color.secondary.opacity(0.3))
            .frame(width: 1, height: 18)
    }
}
