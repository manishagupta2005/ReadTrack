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
        CodeText(snippet.code)
            .highlightLanguage(.python)
            .codeTextColors(.custom(dark: .dark(.atomOne), light: .light(.atomOne)))
            .codeTextStyle(.card(cornerRadius: 12))
            .font(.system(.callout, design: .monospaced))
            .frame(maxWidth: 340)
            .position(snippet.position)
    }
}
