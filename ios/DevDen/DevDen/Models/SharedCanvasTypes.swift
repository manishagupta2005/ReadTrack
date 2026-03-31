//
//  SharedCanvasTypes.swift
//  DevDen
//
//  Shared type definitions used by both the Workspace
//  and preserved Canvas components (e.g. NonLinearCanvasView, CanvasNodeView).
//

import SwiftUI
import UIKit

// MARK: - Formatting Command

enum FormattingCommand: Equatable {
    case toggleBold, toggleItalic, toggleUnderline
    case alignLeft, alignCenter, alignRight
    case bullets, numbered
    case increaseFontSize, decreaseFontSize
}

// MARK: - Text Box Selection State

enum TextBoxSelectionState {
    case deselected
    case selected
    case editing
}

// MARK: - Selection Handle View

struct SelectionHandleView: View {
    var size: CGFloat = 10
    var strokeColor: Color = .accentColor

    var body: some View {
        Circle()
            .fill(Color(UIColor.systemBackground))
            .overlay(
                Circle().strokeBorder(strokeColor, lineWidth: 1.5)
            )
            .frame(width: size, height: size)
    }
}

// MARK: - Grid Layer

final class GridLayer: CALayer, @unchecked Sendable {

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

// MARK: - Shapes

struct TriangleShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

struct DiamondShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.midY))
        path.closeSubpath()
        return path
    }
}

// MARK: - Notifications

extension NSNotification.Name {
    static let undoTextEdits = NSNotification.Name("UndoTextEdits")
    static let redoTextEdits = NSNotification.Name("RedoTextEdits")
}

struct UShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        return p
    }
}

struct ParallelLines: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        p.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        return p
    }
}
