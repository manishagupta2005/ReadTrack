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
                
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark")
                        }
                    }
                    ToolbarItem(placement: .principal) {
                        Menu {
                            // File interactions menu placeholder
                        } label: {
                            HStack(spacing: 4) {
                                Text(codeText.isEmpty ? "Untitled" : "Code Snippet")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                Image(systemName: "chevron.down")
                                    .font(.caption)
                                    .foregroundColor(.orange)
                            }
                        }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button {
                            if !codeText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                onDone(codeText)
                                dismiss()
                            }
                        } label: {
                            Group {
                                if codeText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                    Text("Add")
                                } else {
                                    Image(systemName: "checkmark")
                                        
                                }
                            }
                        }
                        .buttonStyle(.glassProminent)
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
