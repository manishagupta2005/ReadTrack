//
//  BufferBlock.swift
//  DevDen
//
//  Created by Kartik Kaushik on 25/03/26.
//

import SwiftUI

struct BufferBlockView: View {
    @Bindable var block: StructuredBlock
    var isFocused: Bool
    var onFocus: () -> Void

    @State private var inputText = ""
    @FocusState private var inputFocused: Bool

    private let bufferTypes: [(String, BufferType)] = [
        ("Stack", .stack),
        ("Queue", .queue),
        ("Dequeue", .dequeue)
    ]

    var body: some View {
        let content = block.bufferContent

        VStack(alignment: .leading, spacing: 8) {
            // Header with type selector
            HStack {
                Image(systemName: "tray.2")
                    .font(.caption)
                    .foregroundStyle(.orange)

                Menu {
                    ForEach(bufferTypes, id: \.1.hashValue) { name, type in
                        Button(name) {
                            block.bufferContent.type = type
                        }
                    }
                } label: {
                    Text(typeName(content.type))
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.secondary)
                    Image(systemName: "chevron.down")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }

                Spacer()
            }

            // Buffer visualization
            if content.type == .stack {
                stackView(content: content)
            } else {
                queueView(content: content)
            }

            // Input controls
            if isFocused {
                HStack {
                    TextField("Value", text: $inputText)
                        .font(.body.monospaced())
                        .textFieldStyle(.roundedBorder)
                        .focused($inputFocused)
                        .frame(maxWidth: 140)
                        .onSubmit { handlePush() }

                    Button(content.type == .stack ? "Push" : "Enqueue") {
                        handlePush()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.orange)
                    .disabled(inputText.isEmpty)

                    Button(content.type == .stack ? "Pop" : "Dequeue") {
                        handlePop()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.red)
                    .disabled(content.values.isEmpty)

                    Spacer()
                }
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color(UIColor.secondarySystemBackground).opacity(0.5))
        )
        .padding(.vertical, 4)
        .onTapGesture { onFocus() }
    }

    @ViewBuilder
    private func stackView(content: BufferContent) -> some View {
        VStack(spacing: 0) {
            let items = Array(content.values.enumerated().reversed())
            if items.isEmpty {
                Text("Empty Stack")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
                    .frame(width: 100, height: 40)
            } else {
                ForEach(items, id: \.offset) { index, value in
                    Text(value)
                        .font(.headline.monospaced())
                        .foregroundStyle(.primary)
                        .frame(width: 100, height: 40)
                        .background(
                            content.highlightedIndices.contains(index)
                                ? Color.accentColor.opacity(0.3)
                                : Color.clear
                        )
                        .overlay(alignment: .bottom) {
                            if index != items.last?.offset {
                                Rectangle()
                                    .fill(Color.primary.opacity(0.15))
                                    .frame(height: 1)
                            }
                        }
                        .transition(.asymmetric(
                            insertion: .move(edge: .top).combined(with: .opacity),
                            removal: .move(edge: .top).combined(with: .opacity)
                        ))
                }
            }
        }
        .overlay(
            UShape()
                .stroke(Color.primary.opacity(0.5), style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
        )
        .frame(minHeight: 50)
    }

    @ViewBuilder
    private func queueView(content: BufferContent) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 0) {
                let items = Array(content.values.enumerated())
                if items.isEmpty {
                    Text("Empty \(typeName(content.type))")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                        .frame(width: 120, height: 50)
                } else {
                    ForEach(items, id: \.offset) { index, value in
                        Text(value)
                            .font(.headline.monospaced())
                            .foregroundStyle(.primary)
                            .frame(width: 60, height: 50)
                            .background(
                                content.highlightedIndices.contains(index)
                                    ? Color.accentColor.opacity(0.3)
                                    : Color.clear
                            )
                            .overlay(alignment: .trailing) {
                                if index != items.last?.offset {
                                    Rectangle()
                                        .fill(Color.primary.opacity(0.15))
                                        .frame(width: 1)
                                }
                            }
                            .transition(.asymmetric(
                                insertion: .move(edge: .trailing).combined(with: .opacity),
                                removal: .move(edge: .leading).combined(with: .opacity)
                            ))
                    }
                }
            }
            .overlay(
                ParallelLines()
                    .stroke(Color.primary.opacity(0.5), style: StrokeStyle(lineWidth: 2, lineCap: .round))
            )
        }
        .frame(minHeight: 55)
    }

    private func handlePush() {
        guard !inputText.isEmpty else { return }
        withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
            block.bufferContent.values.append(inputText)
            if block.bufferContent.type == .stack {
                block.bufferContent.topIndex = block.bufferContent.values.count - 1
            } else {
                if block.bufferContent.frontIndex == nil { block.bufferContent.frontIndex = 0 }
                block.bufferContent.rearIndex = block.bufferContent.values.count - 1
            }
        }
        inputText = ""
    }

    private func handlePop() {
        guard !block.bufferContent.values.isEmpty else { return }
        withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
            if block.bufferContent.type == .stack {
                block.bufferContent.values.removeLast()
                block.bufferContent.topIndex = block.bufferContent.values.isEmpty ? nil : block.bufferContent.values.count - 1
            } else {
                block.bufferContent.values.removeFirst()
                block.bufferContent.frontIndex = block.bufferContent.values.isEmpty ? nil : 0
                block.bufferContent.rearIndex = block.bufferContent.values.isEmpty ? nil : block.bufferContent.values.count - 1
            }
        }
    }

    private func typeName(_ type: BufferType) -> String {
        switch type {
        case .stack:   return "Stack"
        case .queue:   return "Queue"
        case .dequeue: return "Dequeue"
        }
    }
}
