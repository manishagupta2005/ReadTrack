//
//  SnippetHighlightingView.swift
//  DevDen
//
//  Created by Kartik Kaushik on 13/02/26.
//

import SwiftUI
import HighlightSwift

struct SnippetHighlightingView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var codeText: String = ""

    /// Callback when user taps checkmark — passes the code string back
    var onDone: (String) -> Void

    var body: some View {
        NavigationStack {
            HighlightedCodeEditor(code: $codeText)
                .background(Color(red: 0.12, green: 0.12, blue: 0.14))
                .navigationTitle("Code Snippet")
                .navigationBarTitleDisplayMode(.inline)
                .toolbarBackground(.visible, for: .navigationBar)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark")
                        }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button {
                            onDone(codeText)
                            dismiss()
                        } label: {
                            Image(systemName: "checkmark")
                        }
                        .buttonStyle(.glassProminent)
                        .disabled(codeText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                }
        }
    }
}

#Preview {
    SnippetHighlightingView { code in
        print("Code: \(code)")
    }
}
