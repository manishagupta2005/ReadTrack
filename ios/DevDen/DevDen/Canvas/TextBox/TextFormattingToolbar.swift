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
        HStack(spacing: 12) {
            Button { command = .toggleBold } label: {
                Text("B").bold().frame(width: 24)
            }
            Button { command = .toggleItalic } label: {
                Text("I").italic().frame(width: 24)
            }
            Button { command = .toggleUnderline } label: {
                Text("U").underline(true).frame(width: 24)
            }
            Divider().frame(height: 20)
            Button { alignment = .leading; command = .alignLeft } label: {
                Image(systemName: "text.alignleft").frame(width: 24)
            }
            Button { alignment = .center; command = .alignCenter } label: {
                Image(systemName: "text.aligncenter").frame(width: 24)
            }
            Button { alignment = .trailing; command = .alignRight } label: {
                Image(systemName: "text.alignright").frame(width: 24)
            }
            Divider().frame(height: 20)
            Button { command = .bullets } label: {
                Image(systemName: "list.bullet").frame(width: 24)
            }
            Button { command = .numbered } label: {
                Image(systemName: "list.number").frame(width: 24)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .shadow(color: .black.opacity(0.1), radius: 8, y: 2)
    }
}
