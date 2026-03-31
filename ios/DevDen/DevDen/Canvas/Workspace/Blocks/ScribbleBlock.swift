//
//  ScribbleBlock.swift
//  DevDen
//
//  Created by Kartik Kaushik on 25/03/26.
//

import SwiftUI
import PencilKit

struct ScribbleBlockView: View {
    @Bindable var block: StructuredBlock
    var isFocused: Bool
    var onFocus: () -> Void

    @State private var canvasView = PKCanvasView()
    @State private var toolPicker = PKToolPicker()
    @State private var canvasHeight: CGFloat = 600

    var body: some View {
        ZStack(alignment: .topTrailing) {
            ScribbleCanvas(
                canvasView: $canvasView,
                scribbleData: Binding(
                    get: { block.scribbleData },
                    set: { block.scribbleData = $0 }
                ),
                toolPicker: toolPicker,
                isActive: isFocused,
                canvasHeight: $canvasHeight
            )
            .frame(maxWidth: .infinity)
            .frame(height: canvasHeight)
            .clipped()
        }
        .onChange(of: isFocused) { _, focused in
            if !focused {
                // Content Hugging logic
                if let data = block.scribbleData, let drawing = try? PKDrawing(data: data) {
                    let maxDrawY = drawing.bounds.maxY
                    if maxDrawY.isFinite {
                        let tightHeight = max(100, maxDrawY)
                        if tightHeight < canvasHeight {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                                canvasHeight = tightHeight
                            }
                        }
                    }
                }
            }
        }
        .onTapGesture { onFocus() }
    }
}

// MARK: - ScribbleCanvas

struct ScribbleCanvas: UIViewRepresentable {
    @Binding var canvasView: PKCanvasView
    @Binding var scribbleData: Data?
    var toolPicker: PKToolPicker
    var isActive: Bool
    @Binding var canvasHeight: CGFloat

    func makeUIView(context: Context) -> PKCanvasView {
        canvasView.drawingPolicy = .anyInput
        canvasView.isOpaque = false
        canvasView.backgroundColor = .clear
        canvasView.isScrollEnabled = true
        canvasView.bouncesZoom = true
        canvasView.maximumZoomScale = 5.0
        canvasView.minimumZoomScale = 0.5
        canvasView.delegate = context.coordinator

        toolPicker.addObserver(canvasView)

        let screenWidth: CGFloat
        if let width = canvasView.window?.windowScene?.screen.bounds.width {
            screenWidth = width
        } else if canvasView.bounds.width > 0 {
            screenWidth = canvasView.bounds.width
        } else {
            let intrinsic = canvasView.intrinsicContentSize.width
            screenWidth = intrinsic > 0 ? intrinsic : 600
        }
        canvasView.contentSize = CGSize(width: screenWidth, height: canvasHeight)

        if let data = scribbleData,
           let drawing = try? PKDrawing(data: data) {
            canvasView.drawing = drawing
            context.coordinator.lastSeenData = data
        }

        return canvasView
    }

    func updateUIView(_ uiView: PKCanvasView, context: Context) {
        context.coordinator.parent = self

        let screenWidth: CGFloat
        if let width = uiView.window?.windowScene?.screen.bounds.width {
            screenWidth = width
        } else if uiView.bounds.width > 0 {
            screenWidth = uiView.bounds.width
        } else {
            screenWidth = uiView.intrinsicContentSize.width > 0 ? uiView.intrinsicContentSize.width : 600
        }
        uiView.contentSize = CGSize(width: screenWidth, height: canvasHeight)

        uiView.isUserInteractionEnabled = isActive

        if isActive {
            if !uiView.isFirstResponder {
                uiView.becomeFirstResponder()
            }
            toolPicker.setVisible(true, forFirstResponder: uiView)
        } else {
            if uiView.isFirstResponder {
                uiView.resignFirstResponder()
            }
            toolPicker.setVisible(false, forFirstResponder: uiView)
        }

        if let data = scribbleData {
            if data != context.coordinator.lastSeenData {
                if let drawing = try? PKDrawing(data: data) {
                    uiView.drawing = drawing
                    context.coordinator.lastSeenData = data
                }
            }
        } else if !uiView.drawing.strokes.isEmpty {
            uiView.drawing = PKDrawing()
            context.coordinator.lastSeenData = nil
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    class Coordinator: NSObject, PKCanvasViewDelegate {
        var parent: ScribbleCanvas
        var lastSeenData: Data?

        init(_ parent: ScribbleCanvas) { self.parent = parent }

        func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) {
            let data = canvasView.drawing.dataRepresentation()
            if self.lastSeenData != data {
                self.lastSeenData = data
                parent.scribbleData = data
            }

            // Live-expand canvas dynamically without continuous state polling
            let bounds = canvasView.drawing.bounds
            guard bounds.maxY.isFinite else { return }
            
            let drawingMaxY = bounds.maxY
            // If the user's stroke gets within 150 points of the bottom edge...
            if drawingMaxY > self.parent.canvasHeight - 150 {
                DispatchQueue.main.async {
                    // Instantly increase by a huge chunk to avoid stuttering state changes
                    let needed = self.parent.canvasHeight + 400
                    if needed < 15000 {
                        self.parent.canvasHeight = needed
                    }
                }
            }
        }
    }
}

