//
//  TableBlock.swift
//  DevDen
//
//  Created by Kartik Kaushik on 25/03/26.
//

import SwiftUI

struct TableBlockView: View {
    @Bindable var block: StructuredBlock
    var isFocused: Bool
    var onFocus: () -> Void

    @State private var inputText = ""
    @FocusState private var inputFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            tableHeader
            headerDivider
            tableRows
            if isFocused { addRowSection }
        }
        .background(Color(UIColor.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.12), lineWidth: 1)
        )
        .padding(.vertical, 4)
        .onTapGesture { onFocus() }
    }

    // MARK: - Header

    private var tableHeader: some View {
        let content = block.tableContent
        return HStack(spacing: 0) {
            Text(content.keyLabel.uppercased())
                .font(.subheadline.weight(.bold))
                .foregroundStyle(Color(UIColor.secondaryLabel))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)

            Rectangle()
                .fill(Color.primary.opacity(0.15))
                .frame(width: 1)

            Text(content.valueLabel.uppercased())
                .font(.subheadline.weight(.bold))
                .foregroundStyle(Color(UIColor.secondaryLabel))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
        }
        .background(Color(UIColor.secondarySystemGroupedBackground))
    }

    private var headerDivider: some View {
        Rectangle()
            .fill(Color.primary.opacity(0.15))
            .frame(height: 1)
    }

    // MARK: - Rows

    @ViewBuilder
    private var tableRows: some View {
        let content = block.tableContent
        if content.entries.isEmpty {
            Text("Empty Hash Table")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(Color(UIColor.tertiaryLabel))
                .padding(.vertical, 24)
        } else {
            ForEach(Array(content.entries.enumerated()), id: \.element.id) { index, entry in
                tableRow(entry: entry, index: index, isLast: index == content.entries.count - 1)
            }
        }
    }

    private func tableRow(entry: TableEntry, index: Int, isLast: Bool) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                Text(entry.key)
                    .font(.body.monospaced())
                    .foregroundColor(entry.isHighlighted ? Color.accentColor : Color.primary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 6)

                Rectangle()
                    .fill(Color.primary.opacity(0.1))
                    .frame(width: 1)

                Text(entry.value)
                    .font(.body.monospaced())
                    .foregroundColor(entry.isHighlighted ? Color.accentColor : Color.primary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 6)
            }
            .background(entry.isHighlighted ? Color.accentColor.opacity(0.1) : Color.clear)
            .onTapGesture {
                var c = block.tableContent
                c.entries[index].isHighlighted.toggle()
                block.tableContent = c
            }

            if !isLast {
                Rectangle()
                    .fill(Color.primary.opacity(0.06))
                    .frame(height: 1)
            }
        }
    }

    // MARK: - Add Row

    private var addRowSection: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(Color.primary.opacity(0.08))
                .frame(height: 1)

            HStack {
                TextField("{key:value}", text: $inputText)
                    .font(.body.monospaced())
                    .textFieldStyle(.roundedBorder)
                    .focused($inputFocused)
                    .onSubmit { addRow() }

                Button {
                    addRow()
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .foregroundStyle(.orange)
                }
                .disabled(inputText.isEmpty)
            }
            .padding(10)
        }
    }

    // MARK: - Logic

    private func addRow() {
        var raw = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        if raw.hasPrefix("{") && raw.hasSuffix("}") {
            raw = String(raw.dropFirst().dropLast()).trimmingCharacters(in: .whitespaces)
        }
        let parts = raw.split(separator: ":", maxSplits: 1).map { String($0).trimmingCharacters(in: .whitespaces) }
        guard parts.count == 2, !parts[0].isEmpty else { return }

        var c = block.tableContent
        c.entries.append(TableEntry(id: UUID(), key: parts[0], value: parts[1], isHighlighted: false))
        block.tableContent = c
        inputText = ""
    }
}
