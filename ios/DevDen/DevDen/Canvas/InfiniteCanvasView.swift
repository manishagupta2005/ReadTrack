//
//  InfiniteCanvasView.swift
//  DevDen
//
//  Created by Kartik Kaushik on 12/02/26.
//

import SwiftUI

struct InfiniteCanvasView: View {

    @Binding var offset: CGSize
    @Binding var scale: CGFloat
    @Binding var lastScale: CGFloat

    @State private var currentOffset = CGSize.zero

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Grid background for infinite canvas feel
                GridPatternView(offset: offset, scale: scale)

                // Main canvas content
                CanvasContentView()
                    .offset(offset)
                    .scaleEffect(scale)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(uiColor: .systemBackground))
            .gesture(
                DragGesture()
                    .onChanged { value in
                        offset = CGSize(
                            width: currentOffset.width
                                + value.translation.width,
                            height: currentOffset.height
                                + value.translation.height
                        )
                    }
                    .onEnded { _ in
                        currentOffset = offset
                    }
            )
            .gesture(
                MagnificationGesture()
                    .onChanged { value in
                        let delta = value / lastScale
                        lastScale = value
                        scale *= delta
                    }
                    .onEnded { _ in
                        lastScale = 1.0
                    }
            )
        }
    }
}

struct GridPatternView: View {
    let offset: CGSize
    let scale: CGFloat

    var body: some View {
        Canvas { context, size in
            let step: CGFloat = 40 * scale
            let dotRadius: CGFloat = max(0.75, 1.5 * min(scale, 1.0))

            // Calculate starting offsets so dots align with panning/zooming
            let startX = (offset.width).truncatingRemainder(dividingBy: step)
            let startY = (offset.height).truncatingRemainder(dividingBy: step)

            var y = startY
            while y < size.height {
                var x = startX
                while x < size.width {
                    let rect = CGRect(
                        x: x - dotRadius,
                        y: y - dotRadius,
                        width: dotRadius * 2,
                        height: dotRadius * 2
                    )
                    context.fill(
                        Path(ellipseIn: rect),
                        with: .color(Color.secondary.opacity(0.2))
                    )
                    x += step
                }
                y += step
            }

            context.stroke(Path(), with: .color(.clear))
        }
    }
}

struct CanvasContentView: View {
    var body: some View {
        ZStack {
            Text("Infinite Canvas")
                .font(.largeTitle)
                .foregroundColor(.secondary)
        }
    }
}
