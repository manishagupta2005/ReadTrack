//
//  LoopBlock.swift
//  DevDen
//
//  Created by Kartik Kaushik on 25/03/26.
//

import SwiftUI

struct LoopBlockView: View {
    @Bindable var block: StructuredBlock
    var isFocused: Bool
    var onFocus: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Loop header
            HStack {
                Image(systemName: "repeat")
                    .font(.caption)
                    .foregroundStyle(.orange)

                TextField("while condition", text: $block.loopCondition)
                    .font(.caption.weight(.bold).monospaced())
                    .foregroundStyle(.orange)
                    .textFieldStyle(.plain)

                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)

            // Loop body with accent left border
            HStack(alignment: .top, spacing: 0) {
                // Accent left bar
                Rectangle()
                    .fill(Color.orange.opacity(0.6))
                    .frame(width: 3)

                // Loop content
                VStack(alignment: .leading, spacing: 4) {
                    if block.loopBlocks.isEmpty {
                        Button {
                            let newBlock = StructuredBlock(type: .text)
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                block.loopBlocks.append(newBlock)
                            }
                        } label: {
                            HStack {
                                Image(systemName: "plus.circle")
                                    .font(.caption2)
                                Text("Add loop body")
                                    .font(.caption2)
                            }
                            .foregroundStyle(.secondary)
                            .padding(.vertical, 16)
                            .frame(maxWidth: .infinity)
                        }
                    } else {
                        ForEach(block.loopBlocks) { subBlock in
                            miniLoopBlockView(for: subBlock)
                        }

                        Button {
                            let newBlock = StructuredBlock(type: .text)
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                block.loopBlocks.append(newBlock)
                            }
                        } label: {
                            Image(systemName: "plus.circle")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .padding(.vertical, 4)
                        }
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color.orange.opacity(0.03))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .strokeBorder(Color.orange.opacity(0.15), lineWidth: 1)
        )
        .padding(.vertical, 4)
        .onTapGesture { onFocus() }
    }

    @ViewBuilder
    private func miniLoopBlockView(for subBlock: StructuredBlock) -> some View {
        switch subBlock.type {
        case .text:
            TextField("Text", text: Binding(
                get: { String(subBlock.attributedText.characters) },
                set: { subBlock.attributedText = AttributedString($0) }
            ))
            .font(.caption)
            .textFieldStyle(.plain)
            .padding(.vertical, 4)

        case .array:
            HStack(spacing: 2) {
                ForEach(subBlock.arrayContent.values.prefix(8), id: \.self) { val in
                    Text(val)
                        .font(.caption2.monospaced())
                        .frame(width: 24, height: 24)
                        .background(Color.primary.opacity(0.06))
                        .border(Color.primary.opacity(0.1), width: 0.5)
                }
            }
            .padding(.vertical, 2)

        default:
            Text(subBlock.type.displayName)
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
    }
}
