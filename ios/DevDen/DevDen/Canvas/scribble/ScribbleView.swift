//
//  ScribbleView.swift
//  DevDen
//
//  Created by Kartik Kaushik on 13/02/26.
//

import SwiftUI
import PencilKit

struct ScribbleView: UIViewRepresentable {
    @Binding var canvasView: PKCanvasView
    var toolPicker: PKToolPicker
    var colorScheme: ColorScheme
    @Binding var scribbleData: Data?
    var isScribbleMode: Bool
    var transform: CanvasTransformState
    
    /// Called when a new stroke begins
    var onStrokeBegan: () -> Void = {}

    private let massiveSize = CGSize(width: 20000, height: 20000)

    func makeUIView(context: Context) -> PKCanvasView {
        canvasView.drawingPolicy = .anyInput
        canvasView.isOpaque = false
        canvasView.backgroundColor = .clear
        canvasView.contentSize = massiveSize
        canvasView.isScrollEnabled = false
        canvasView.minimumZoomScale = 1.0
        canvasView.maximumZoomScale = 1.0
        canvasView.layer.anchorPoint = CGPoint(x: 0.5, y: 0.5)

        // Pass pinch through to InfiniteCanvasUIView underneath
        canvasView.gestureRecognizers?
            .filter { $0 is UIPinchGestureRecognizer }
            .forEach { $0.isEnabled = false }

        if let data = scribbleData,
           let drawing = try? PKDrawing(data: data) {
            canvasView.drawing = drawing
        }

        canvasView.delegate = context.coordinator
        toolPicker.addObserver(canvasView)

        DispatchQueue.main.async {
            centerContentOffset(uiView: canvasView)
            canvasView.transform = transform.affineTransform
            if isScribbleMode {
                toolPicker.setVisible(true, forFirstResponder: canvasView)
                canvasView.becomeFirstResponder()
            }
        }


        return canvasView
    }

    func updateUIView(_ uiView: PKCanvasView, context: Context) {
        toolPicker.overrideUserInterfaceStyle = colorScheme == .dark ? .dark : .light

        // Single source of truth — affineTransform from CanvasTransformState
//        uiView.transform = transform.affineTransform

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
            uiView.isUserInteractionEnabled = isScribbleMode
        }

        if isScribbleMode {
            toolPicker.setVisible(true, forFirstResponder: uiView)
            uiView.becomeFirstResponder()
        } else {
            toolPicker.setVisible(false, forFirstResponder: uiView)
            uiView.resignFirstResponder()
        }

        if let data = scribbleData,
           let drawing = try? PKDrawing(data: data),
           uiView.drawing.dataRepresentation() != data {
            uiView.drawing = drawing
        }
    }

    private func centerContentOffset(uiView: PKCanvasView) {
        let screenBounds: CGRect
        if let window = uiView.window,
           let screen = window.windowScene?.screen {
            screenBounds = screen.bounds
        } else {
            screenBounds = uiView.bounds
        }
        let baseCenterX = (massiveSize.width  - screenBounds.width)  / 2
        let baseCenterY = (massiveSize.height - screenBounds.height) / 2
        uiView.setContentOffset(CGPoint(x: baseCenterX, y: baseCenterY), animated: false)
    }

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    class Coordinator: NSObject, PKCanvasViewDelegate {
        var parent: ScribbleView
        init(_ parent: ScribbleView) { self.parent = parent }

        func canvasViewDidBeginUsingTool(_ canvasView: PKCanvasView) {
            parent.onStrokeBegan()
        }

        func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) {
            parent.scribbleData = canvasView.drawing.dataRepresentation()
        }
    }
}
