//
//  CanvasTransformState.swift
//  DevDen
//
//  Created by Kartik Kaushik on 20/03/26.
//

import UIKit
import Observation

@Observable
final class CanvasTransformState {

    var offset: CGSize = .zero
    var scale: CGFloat = 1.0

    let minScale: CGFloat = 0.2
    let maxScale: CGFloat = 5.0

    // MARK: Pan
    func applyPan(delta: CGSize) {
        offset.width  += delta.width
        offset.height += delta.height
    }

    // MARK: Pinch
    // Keeps the canvas point under the pinch midpoint fixed
    func applyPinch(delta: CGFloat, midpoint: CGPoint) {
        let oldScale = scale
        let newScale = min(max(oldScale * delta, minScale), maxScale)
        scale = newScale
        offset.width  = midpoint.x - (midpoint.x - offset.width)  * (newScale / oldScale)
        offset.height = midpoint.y - (midpoint.y - offset.height) * (newScale / oldScale)
    }

    // MARK: CGAffineTransform
    // Used by UIKit views (ScribbleView etc)
    // Translate then scale — correct order for pinch midpoint anchoring
    var affineTransform: CGAffineTransform {
        CGAffineTransform(translationX: offset.width, y: offset.height)
            .scaledBy(x: scale, y: scale)
    }

    // MARK: Canvas coordinate helpers
    // Convert screen point to canvas coordinate space
    func toCanvasPoint(_ screenPoint: CGPoint) -> CGPoint {
        CGPoint(
            x: (screenPoint.x - offset.width)  / scale,
            y: (screenPoint.y - offset.height) / scale
        )
    }

    // Convert screen center to canvas coordinate space
    func canvasCenter(in screenSize: CGSize) -> CGPoint {
        toCanvasPoint(CGPoint(x: screenSize.width / 2, y: screenSize.height / 2))
    }

    // MARK: Reset
    func reset() {
        offset = .zero
        scale  = 1.0
    }
}
