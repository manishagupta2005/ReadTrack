//
//  GridLayerView.swift
//  DevDen
//
//  Created by Kartik Kaushik on 20/03/26.
//

import UIKit

// MARK: - Grid CALayer
// Renders dot grid pattern for infinite canvas background.
// CALayer is @MainActor in Swift 6, so subclass inherits that isolation.
// However, CALayer declares its init/draw as nonisolated, so overrides
// must also be marked nonisolated explicitly.
final class GridLayer: CALayer, @unchecked Sendable {

    // Stored properties — accessed only from main thread via CALayer.
    nonisolated(unsafe) var offset: CGSize = .zero {
        didSet { setNeedsDisplay() }
    }

    nonisolated(unsafe) var scale: CGFloat = 1.0 {
        didSet { setNeedsDisplay() }
    }

    // MARK: Init
    nonisolated override init() {
        super.init()
        needsDisplayOnBoundsChange = true
    }

    nonisolated override init(layer: Any) {
        super.init(layer: layer)
        if let other = layer as? GridLayer {
            offset = other.offset
            scale  = other.scale
        }
    }

    nonisolated required init?(coder: NSCoder) {
        super.init(coder: coder)
        needsDisplayOnBoundsChange = true
    }

    // MARK: Draw
    // Called on the main thread by Core Animation.
    nonisolated override func draw(in ctx: CGContext) {
        let step: CGFloat      = 40 * scale
        let dotRadius: CGFloat = max(0.75, 1.5 * min(scale, 1.0))
        let startX = offset.width.truncatingRemainder(dividingBy: step)
        let startY = offset.height.truncatingRemainder(dividingBy: step)

        ctx.setFillColor(UIColor.secondaryLabel.withAlphaComponent(0.2).cgColor)

        var y = startY
        while y < bounds.height {
            var x = startX
            while x < bounds.width {
                ctx.fillEllipse(in: CGRect(
                    x: x - dotRadius,
                    y: y - dotRadius,
                    width:  dotRadius * 2,
                    height: dotRadius * 2
                ))
                x += step
            }
            y += step
        }
    }
}
