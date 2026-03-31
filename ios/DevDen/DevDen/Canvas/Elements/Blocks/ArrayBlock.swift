//
//  ArrayBlock.swift
//  DevDen
//
//  Created by Kartik Kaushik on 25/03/26.
//

import SwiftUI

struct ArrayBlockView: View {
    @Bindable var block: StructuredBlock
    var isFocused: Bool
    var onFocus: () -> Void

    @State private var isEditing = false
    @State private var inputText = ""
    @State private var pointerLabelInput = ""
    @State private var showPointerAlert = false
    @State private var pendingPointerIndex: Int = 0
    @FocusState private var inputFocused: Bool

    private let cellWidth: CGFloat = 44
    private let cellHeight: CGFloat = 44
    private let cellSpacing: CGFloat = 4

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            arrayHeader
            arrayGridWithPointers
            if isEditing { arrayEditor }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color(UIColor.secondarySystemBackground).opacity(0.5))
        )
        .padding(.vertical, 4)
        .onTapGesture { onFocus() }
        .onAppear { inputText = block.arrayContent.values.joined(separator: ", ") }
        .alert("Add Pointer", isPresented: $showPointerAlert) {
            TextField("Label (i, j, left…)", text: $pointerLabelInput)
            Button("Add") { addPointer() }
            Button("Cancel", role: .cancel) { pointerLabelInput = "" }
        } message: {
            Text("Enter a label for the pointer at index \(pendingPointerIndex)")
        }
    }

    // MARK: - Header

    private var arrayHeader: some View {
        let content = block.arrayContent
        return HStack {
            Image(systemName: "square.grid.2x2").font(.caption).foregroundStyle(.orange)
            Text(content.is2D ? "2D Array" : "Array").font(.caption.weight(.medium)).foregroundStyle(.secondary)
            Spacer()

            Button {
                var c = block.arrayContent
                c.is2D.toggle()
                if c.is2D {
                    c.rows = 2; c.cols = max(1, c.values.count / 2)
                    let needed = (c.rows ?? 1) * (c.cols ?? 1)
                    while c.values.count < needed { c.values.append("") }
                } else {
                    c.rows = 1; c.cols = c.values.count
                }
                block.arrayContent = c
            } label: {
                Text(content.is2D ? "1D" : "2D")
                    .font(.caption2.weight(.bold))
                    .padding(.horizontal, 8).padding(.vertical, 3)
                    .background(Capsule().fill(Color.primary.opacity(0.08)))
            }

            if isFocused {
                Button {
                    isEditing.toggle()
                    if isEditing { inputFocused = true }
                } label: {
                    Image(systemName: isEditing ? "checkmark.circle.fill" : "pencil.circle")
                        .foregroundStyle(.orange)
                }
            }
        }
    }

    // MARK: - Grid + Pointers

    private var arrayGridWithPointers: some View {
        let content = block.arrayContent
        let cols = content.cols ?? content.values.count
        let rows = content.rows ?? 1

        return ScrollView(.horizontal, showsIndicators: false) {
            VStack(spacing: 0) {
                // Grid
                VStack(spacing: cellSpacing) {
                    ForEach(0..<rows, id: \.self) { r in
                        HStack(spacing: cellSpacing) {
                            ForEach(0..<cols, id: \.self) { c in
                                let idx = r * cols + c
                                arrayCellView(index: idx, content: content)
                            }
                        }
                    }
                }

                // Pointer row (only for 1D arrays)
                if !content.is2D {
                    pointerRow(cols: cols, content: content)
                }
            }
        }
    }

    private func arrayCellView(index: Int, content: ArrayContent) -> some View {
        let isHighlighted = content.highlightedIndices.contains(index)
        let hasPointer = content.pointers.contains(where: { $0.index == index })

        return ZStack {
            Rectangle()
                .fill(isHighlighted ? Color.accentColor.opacity(0.3) : Color.primary.opacity(0.06))
                .border(isHighlighted ? Color.accentColor : Color.primary.opacity(0.12), width: 1)

            if index < content.values.count {
                Text(content.values[index])
                    .font(.headline.monospaced())
                    .foregroundStyle(.primary)
            }

            // Dot indicator if pointer exists
            if hasPointer {
                Circle()
                    .fill(Color.orange)
                    .frame(width: 5, height: 5)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                    .padding(.bottom, 2)
            }
        }
        .frame(width: cellWidth, height: cellHeight)
        .onTapGesture {
            onFocus()
            var c = block.arrayContent
            if let existing = c.highlightedIndices.firstIndex(of: index) {
                c.highlightedIndices.remove(at: existing)
            } else {
                c.highlightedIndices.append(index)
            }
            block.arrayContent = c
        }
        .contextMenu {
            if !hasPointer {
                Button {
                    pendingPointerIndex = index
                    pointerLabelInput = ""
                    showPointerAlert = true
                } label: {
                    Label("Add Pointer", systemImage: "arrow.up.to.line")
                }
            }

            Button {
                var c = block.arrayContent
                let hl = c.highlightedIndices.contains(index)
                if hl { c.highlightedIndices.removeAll { $0 == index } }
                else { c.highlightedIndices.append(index) }
                block.arrayContent = c
            } label: {
                Label(
                    content.highlightedIndices.contains(index) ? "Remove Highlight" : "Highlight",
                    systemImage: content.highlightedIndices.contains(index) ? "sun.max.fill" : "sun.max"
                )
            }
        }
    }

    // MARK: - Pointer Row

    private func pointerRow(cols: Int, content: ArrayContent) -> some View {
        let totalWidth = CGFloat(cols) * cellWidth + CGFloat(max(0, cols - 1)) * cellSpacing

        return ZStack(alignment: .topLeading) {
            Color.clear.frame(width: totalWidth, height: 28)

            ForEach(Array(content.pointers.enumerated()), id: \.element.label) { pIdx, pointer in
                let xOffset = CGFloat(pointer.index) * (cellWidth + cellSpacing) + cellWidth / 2

                VStack(spacing: 1) {
                    Image(systemName: "arrowtriangle.up.fill")
                        .font(.system(size: 6))
                        .foregroundStyle(pointerColor(pointer.color))
                    Text(pointer.label)
                        .font(.caption2.weight(.bold).monospaced())
                        .foregroundStyle(pointerColor(pointer.color))
                }
                .frame(width: cellWidth)
                .position(x: xOffset, y: 14)
                .onTapGesture {
                    // Tap to delete pointer
                    var c = block.arrayContent
                    c.pointers.remove(at: pIdx)
                    block.arrayContent = c
                }
                .gesture(
                    DragGesture()
                        .onEnded { value in
                            // Drag to move pointer to new index
                            let newIdx = Int(round((value.location.x) / (cellWidth + cellSpacing)))
                            let clamped = max(0, min(newIdx, cols - 1))
                            var c = block.arrayContent
                            c.pointers[pIdx].index = clamped
                            block.arrayContent = c
                        }
                )
            }
        }
        .frame(height: content.pointers.isEmpty ? 0 : 28)
    }

    // MARK: - Editor

    private var arrayEditor: some View {
        HStack {
            TextField("e.g. 1, 2, 3", text: $inputText)
                .font(.body.monospaced()).textFieldStyle(.roundedBorder)
                .focused($inputFocused)
                .onSubmit { parseInput() }
            Button("Apply") { parseInput() }
                .buttonStyle(.borderedProminent).tint(.orange)
                .disabled(inputText.isEmpty)
        }
        .padding(.top, 4)
    }

    // MARK: - Logic

    private func parseInput() {
        let comps = inputText.split(separator: ",").map { String($0).trimmingCharacters(in: .whitespaces) }
        var c = block.arrayContent; c.values = comps
        if !c.is2D { c.cols = comps.count; c.rows = 1 }
        // Clamp pointers to new bounds
        c.pointers = c.pointers.filter { $0.index < comps.count }
        block.arrayContent = c; isEditing = false
    }

    private func addPointer() {
        guard !pointerLabelInput.isEmpty else { return }
        var c = block.arrayContent
        // Remove existing pointer with same label
        c.pointers.removeAll { $0.label == pointerLabelInput }
        c.pointers.append(ArrayPointer(index: pendingPointerIndex, label: pointerLabelInput, color: "orange"))
        block.arrayContent = c
        pointerLabelInput = ""
    }

    private func pointerColor(_ colorStr: String) -> Color {
        switch colorStr {
        case "blue": return .blue
        case "green": return .green
        case "red": return .red
        case "purple": return .purple
        default: return .orange
        }
    }
}
