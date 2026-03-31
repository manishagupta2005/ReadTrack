//
//  IfElseBlock.swift
//  DevDen
//
//  Created by Kartik Kaushik on 25/03/26.
//

import SwiftUI

struct IfElseBlockView: View {
    @Bindable var block: StructuredBlock
    var isFocused: Bool
    var focusedBlockId: UUID?
    var onFocus: () -> Void
    var onFocusSubBlock: ((UUID) -> Void)?

    @State private var selectedCaseIndex: Int = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Header
            HStack {
                Image(systemName: "arrow.triangle.branch")
                    .font(.caption).foregroundStyle(.orange)
                Text("Conditional")
                    .font(.caption.weight(.medium)).foregroundStyle(.secondary)
                Spacer()

                // Add "Add Case" button
                if isFocused {
                    Button {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                            let newCase = ConditionalCase(label: "Case \(block.cases.count + 1)")
                            block.cases.append(newCase)
                            selectedCaseIndex = block.cases.count - 1
                        }
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "plus")
                            Text("Add Case")
                        }
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.orange)
                    }
                }
            }

            // Bubble toggle
            caseToggle

            // Active case content
            if selectedCaseIndex < block.cases.count {
                activeCaseView
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(accentForCase(selectedCaseIndex).opacity(0.03))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(accentForCase(selectedCaseIndex).opacity(0.15), lineWidth: 1)
        )
        .padding(.vertical, 4)
        .onTapGesture { onFocus() }
    }

    // MARK: - Bubble Toggle

    private var caseToggle: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(Array(block.cases.enumerated()), id: \.element.id) { index, c in
                    let isSelected = index == selectedCaseIndex
                    let accent = accentForCase(index)

                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) {
                            selectedCaseIndex = index
                        }
                    } label: {
                        Text(c.label.isEmpty ? labelPlaceholder(index) : c.label)
                            .font(.caption.weight(isSelected ? .bold : .medium).monospaced())
                            .foregroundStyle(isSelected ? .white : accent)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(
                                Capsule()
                                    .fill(isSelected ? accent : accent.opacity(0.1))
                            )
                    }
                    .contextMenu {
                        if block.cases.count > 2 && index != 0 && index != block.cases.count - 1 {
                            Button(role: .destructive) {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) {
                                    block.cases.remove(at: index)
                                    selectedCaseIndex = min(selectedCaseIndex, block.cases.count - 1)
                                }
                            } label: {
                                Label("Remove", systemImage: "trash")
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 2)
        }
    }

    // MARK: - Active Case Content

    private var activeCaseView: some View {
        VStack(alignment: .leading, spacing: 6) {
            // Editable condition label
            TextField(labelPlaceholder(selectedCaseIndex), text: $block.cases[selectedCaseIndex].label)
                .font(.caption.weight(.bold).monospaced())
                .foregroundStyle(accentForCase(selectedCaseIndex))
                .textFieldStyle(.plain)
                .padding(.bottom, 2)

            // Blocks inside this case
            if block.cases[selectedCaseIndex].blocks.isEmpty {
                Rectangle()
                    .fill(Color.primary.opacity(0.01))
                    .frame(height: 60)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            let newBlock = StructuredBlock(type: .text)
                            block.cases[selectedCaseIndex].blocks.append(newBlock)
                            onFocusSubBlock?(newBlock.id)
                        }
                    }
                    .overlay {
                        Text("Tap to add content")
                            .font(.caption2.monospaced())
                            .foregroundStyle(.tertiary)
                    }
            } else {
                ForEach(block.cases[selectedCaseIndex].blocks) { sub in
                    miniBlockRouter(for: sub)
                }
            }
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(accentForCase(selectedCaseIndex).opacity(0.04))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .strokeBorder(accentForCase(selectedCaseIndex).opacity(0.12), lineWidth: 1)
        )
    }

    // MARK: - Mini Block Router

    @ViewBuilder
    private func miniBlockRouter(for sub: StructuredBlock) -> some View {
        let isSubFocused = focusedBlockId == sub.id
        
        Group {
            switch sub.type {
            case .text:
                TextBlockView(
                    block: sub,
                    isFocused: isSubFocused,
                    onFocus: { onFocusSubBlock?(sub.id) },
                    onReturn: {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                            if let idx = block.cases[selectedCaseIndex].blocks.firstIndex(where: { $0.id == sub.id }) {
                                block.cases[selectedCaseIndex].blocks.insert(StructuredBlock(type: .text), at: idx + 1)
                            }
                        }
                    },
                    onDelete: {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) {
                            block.cases[selectedCaseIndex].blocks.removeAll { $0.id == sub.id }
                        }
                    }
                )
            case .codeSnippet:
                CodeBlockView(block: sub, isFocused: isSubFocused, onFocus: { onFocusSubBlock?(sub.id) })
            case .array:
                ArrayBlockView(block: sub, isFocused: isSubFocused, onFocus: { onFocusSubBlock?(sub.id) })
            case .buffer:
                BufferBlockView(block: sub, isFocused: isSubFocused, onFocus: { onFocusSubBlock?(sub.id) })
            case .table:
                TableBlockView(block: sub, isFocused: isSubFocused, onFocus: { onFocusSubBlock?(sub.id) })
            case .shape:
                ShapeBlockView(block: sub, isFocused: isSubFocused, onFocus: { onFocusSubBlock?(sub.id) }, selectedShapeType: .rectangle)
            case .scribble:
                ScribbleBlockView(block: sub, isFocused: isSubFocused, onFocus: { onFocusSubBlock?(sub.id) })
            case .stepMarker:
                StepMarkerBlockView(block: sub, stepNumber: 0)
            case .ifElse, .nonLinear, .loop:
                Text(sub.type.displayName).font(.caption2).foregroundStyle(.tertiary)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture { onFocusSubBlock?(sub.id) }
        .contextMenu {
            Button(role: .destructive) {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) {
                    block.cases[selectedCaseIndex].blocks.removeAll { $0.id == sub.id }
                }
            } label: {
                Label("Delete \(sub.type.displayName)", systemImage: "trash")
            }
        }
    }

    // MARK: - Helpers

    private func accentForCase(_ index: Int) -> Color {
        let colors: [Color] = [.orange, .blue, .purple, .green, .pink, .cyan]
        return colors[index % colors.count]
    }

    private func labelPlaceholder(_ index: Int) -> String {
        return "Case \(index + 1)"
    }
}
