//
//  InputAccessoryBar.swift
//  DevDen
//
//  Created by Kartik Kaushik on 25/03/26.
//

import SwiftUI

struct InputAccessoryBar: View {
    var onBold: () -> Void
    var onItalic: () -> Void
    var onUnderline: () -> Void
    var onAlignLeft: () -> Void
    var onAlignCenter: () -> Void
    var onAlignRight: () -> Void
    var onBullets: () -> Void
    var onNumbered: () -> Void
    var onIncreaseFontSize: () -> Void
    var onDecreaseFontSize: () -> Void
    var onInsertBlock: () -> Void

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 16) {
                // Font Adjustment
                Group {
                    Button { onDecreaseFontSize() } label: { Image(systemName: "textformat.size.smaller") }
                    Button { onIncreaseFontSize() } label: { Image(systemName: "textformat.size.larger") }
                }

                Divider().frame(height: 20)

                // Traits
                Group {
                    Button { onBold() } label: { Image(systemName: "bold") }
                    Button { onItalic() } label: { Image(systemName: "italic") }
                    Button { onUnderline() } label: { Image(systemName: "underline") }
                }

                Divider().frame(height: 20)

                // Alignment Options Removed per UX Guidelines

                // Lists
                Group {
                    Button { onBullets() } label: { Image(systemName: "list.bullet") }
                    Button { onNumbered() } label: { Image(systemName: "list.number") }
                }

                Divider().frame(height: 20)

                // Insert
                Button { onInsertBlock() } label: { Image(systemName: "paperclip") }
            }
            .font(.body)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
        }
        .background(Color(UIColor.systemGray6))
    }
}
