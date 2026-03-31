//
//  CodeBlock.swift
//  DevDen
//
//  Created by Kartik Kaushik on 25/03/26.
//

import HighlightSwift
import SwiftUI

struct CodeBlockView: View {
    @Bindable var block: StructuredBlock
    var isFocused: Bool
    var onFocus: () -> Void

    @State private var isEditing    = false
    @State private var isHighlighted = false

    // Tuples in ForEach need an explicit id — use index-based struct instead
    private struct LangOption: Identifiable {
        let id: Int
        let name: String
        let lang: DevCodeLanguage
    }

    private let languages: [LangOption] = [
        LangOption(id: 0, name: "Swift",  lang: .swift),
        LangOption(id: 1, name: "Python", lang: .python),
        LangOption(id: 2, name: "Java",   lang: .java),
        LangOption(id: 3, name: "C++",    lang: .cpp),
    ]

    var body: some View {
        VStack(spacing: 0) {
            // MARK: Header
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: "chevron.left.forwardslash.chevron.right")
                        .font(.caption)
                        .foregroundStyle(.orange)

                    Menu {
                        ForEach(languages) { option in         
                            Button(option.name) {
                                block.codeLanguage = option.lang
                            }
                        }
                    } label: {
                        Text(block.codeLanguage.displayName)
                            .font(.caption.weight(.medium))
                            .foregroundStyle(.secondary)
                    }
                }

                Spacer()

                Button {
                    UIPasteboard.general.string = block.code
                } label: {
                    Image(systemName: "doc.on.doc")
                        .font(.caption)
                }
                .foregroundStyle(.secondary)
            }
            .glassEffect(
                .clear.interactive(),
                in: RoundedRectangle(cornerRadius: 12, style: .continuous)
            )
            .padding(.horizontal, 12)
            .padding(.vertical, 8)

            // MARK: Code Preview
            ScrollView(.horizontal, showsIndicators: false) {
                if block.code.isEmpty {
                    Text("Tap to add code")
                        .font(.caption.monospaced())
                        .foregroundStyle(.tertiary)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 12)
                } else {
                    Group {
                        if isHighlighted {
                            CodeText(block.code)
                                .font(.caption2.monospaced())
                                .fixedSize(horizontal: true, vertical: true)
                        } else {
                            Text(block.code)
                                .font(.caption2.monospaced())
                                .fixedSize(horizontal: true, vertical: true)
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .frame(maxWidth: .infinity)
            // Re-trigger highlight after code or language changes
            .task(id: block.code) {
                isHighlighted = false
                try? await Task.sleep(for: .milliseconds(150))
                isHighlighted = true
            }
            .onChange(of: block.codeLanguage) {   // ← also re-highlight on language switch
                isHighlighted = false
                Task {
                    try? await Task.sleep(for: .milliseconds(150))
                    isHighlighted = true
                }
            }
        }
        .onTapGesture {
            onFocus()
            isEditing = true
        }
        .sheet(isPresented: $isEditing) {
            NavigationStack {
                HighlightedCodeEditor(code: $block.code, language: block.codeLanguage)
                    .navigationTitle("Edit Code")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button {
                                isEditing = false
                            } label: {
                                Image(systemName: "checkmark")
                            }
                            .buttonStyle(.glassProminent)
                        }
                    }
            }
        }
        .padding(.vertical, 4)
    }
}
