//
//  StepMarkerBlock.swift
//  DevDen
//
//  Created by Kartik Kaushik on 25/03/26.
//

import SwiftUI

struct StepMarkerBlockView: View {
    @Bindable var block: StructuredBlock
    var stepNumber: Int

    var body: some View {
        HStack(spacing: 12) {
            // Left line
            Rectangle()
                .fill(Color.orange.opacity(0.4))
                .frame(height: 1)

            // Step label
            Text(block.stepLabel.isEmpty ? "Step \(stepNumber)" : block.stepLabel)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(.orange)
                .lineLimit(1)

            // Right line
            Rectangle()
                .fill(Color.orange.opacity(0.4))
                .frame(height: 1)
        }
        .padding(.vertical, 16)
        .contentShape(Rectangle())
    }
}
