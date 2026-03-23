//
//  CodeSnippetBox.swift
//  DevDen
//
//  Created by Kartik Kaushik on 10/03/26.
//

import SwiftUI
import HighlightSwift

// MARK: - Canvas Code Snippet Model
struct CanvasCodeSnippet: Identifiable {
    let id = UUID()
    var code: String
    var position: CGPoint
}

// MARK: - Code Snippet Box View (rendered on canvas)
struct CodeSnippetBoxView: View {
    let snippet: CanvasCodeSnippet

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: "chevron.left.forwardslash.chevron.right")
                        .font(.caption)
                        .foregroundColor(.orange)
                    Text("Code Snippet")
                        .font(.caption)
                        
                }
                
                Spacer()
                
                Button {
                    UIPasteboard.general.string = snippet.code
                } label: {
                    Image(systemName: "doc.on.doc")
                        .font(.caption)
                        .padding(5)
                }
//                .buttonStyle(.glass)
            }
            .padding(5)
            .padding(.horizontal, 8)
            .glassEffect(.clear.interactive(), in: RoundedRectangle(cornerRadius: 24))
            // Code Content
            CodeText(snippet.code)
//                .highlightLanguage(.)
                .codeTextColors(.custom(dark: .dark(.atomOne), light: .light(.atomOne)))
                .codeTextStyle(.plain)
//                .font(.system(size: 12, design: .monospaced))
                .font(.caption2.monospaced())
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
            
            // Footer
            HStack(spacing: 4) {
                Image(systemName: "chevron.down")
                Text("Show full code")
            }
            .font(.footnote)
            .foregroundStyle(.secondary)
        }
        .glassEffect(.regular.interactive(), in: RoundedRectangle(cornerRadius: 24))
        .frame(maxWidth: 320, maxHeight: 300)
        .position(snippet.position)
    }
}
