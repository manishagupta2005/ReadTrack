//
//  NonLinearBlock.swift
//  DevDen
//
//  Created by Kartik Kaushik on 25/03/26.
//

import SwiftUI

struct NonLinearBlockView: View {
    @Bindable var block: StructuredBlock
    var isFocused: Bool
    var onFocus: () -> Void

    @State private var showFullCanvas = false

    private let previewHeight: CGFloat = 200

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Image(systemName: "point.3.connected.trianglepath.dotted")
                    .font(.caption)
                    .foregroundStyle(.orange)
                Text("Graph Editor")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)

                Spacer()

                if !block.canvasElements.isEmpty {
                    Text("\(block.canvasElements.count) nodes")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
            }
            .padding(.horizontal, 12)
            .padding(.top, 10)
            .padding(.bottom, 6)

            // Thumbnail preview
            ZStack {
                if let thumbnail = block.thumbnail {
                    Image(uiImage: thumbnail)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(maxWidth: .infinity)
                        .frame(height: previewHeight)
                } else {
                    Rectangle()
                        .fill(Color.primary.opacity(0.02))
                        .frame(height: previewHeight)

                    VStack(spacing: 8) {
                        Image(systemName: "point.3.connected.trianglepath.dotted")
                            .font(.title)
                            .foregroundStyle(.tertiary)
                        Text("Tap to edit")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    }
                }
            }
            .frame(height: previewHeight)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .padding(.horizontal, 12)
            .padding(.bottom, 10)
        }
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color(UIColor.secondarySystemBackground).opacity(0.5))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(isFocused ? Color.orange.opacity(0.4) : Color.primary.opacity(0.08), lineWidth: 1)
        )
        .padding(.vertical, 4)
        .contentShape(Rectangle())
        .onTapGesture {
            onFocus()
            showFullCanvas = true
        }
        .navigationDestination(isPresented: $showFullCanvas) {
            NonLinearCanvasView(
                elements: $block.canvasElements,
                onDismiss: { snapshot in
                    block.thumbnail = snapshot
                    showFullCanvas = false
                }
            )
        }
    }
}
