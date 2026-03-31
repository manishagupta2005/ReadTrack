//
//  InfiniteCanvasView.swift
//  DevDen
//
//  Created by Kartik Kaushik on 12/02/26.
//

import SwiftUI
import UIKit

struct InfiniteCanvasView: UIViewRepresentable {
    var transform: CanvasTransformState
    var isEditingMode: Bool
    var onTap: () -> Void

    func makeUIView(context: Context) -> InfiniteCanvasUIView {
        let view = InfiniteCanvasUIView()
        view.coordinator = context.coordinator
        view.onTap = onTap
        return view
    }

    func updateUIView(_ uiView: InfiniteCanvasUIView, context: Context) {
        context.coordinator.transform = transform
        uiView.setEditingMode(isEditingMode)
        uiView.updateTransform(offset: transform.offset, scale: transform.scale)
    }

    func makeCoordinator() -> Coordinator { Coordinator(transform) }

    class Coordinator: NSObject {
        var transform: CanvasTransformState
        init(_ transform: CanvasTransformState) { self.transform = transform }

        func onPan(delta: CGSize) {
            transform.applyPan(delta: delta)
        }

        func onPinch(delta: CGFloat, midpoint: CGPoint) {
            transform.applyPinch(delta: delta, midpoint: midpoint)
        }
    }
}

final class InfiniteCanvasUIView: UIView {

    weak var coordinator: InfiniteCanvasView.Coordinator?
    var onTap: (() -> Void)?

    private let gridLayer = GridLayer()
    private var panStart: CGSize = .zero
    private var lastPinchScale: CGFloat = 1.0

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        backgroundColor = .clear
        layer.addSublayer(gridLayer)

        let pan = UIPanGestureRecognizer(target: self, action: #selector(handlePan))
        pan.maximumNumberOfTouches = 1
        pan.delegate = self
        addGestureRecognizer(pan)

        let pinch = UIPinchGestureRecognizer(target: self, action: #selector(handlePinch))
        pinch.delegate = self
        addGestureRecognizer(pinch)

        let tap = UITapGestureRecognizer(target: self, action: #selector(handleTap))
        addGestureRecognizer(tap)
    }

    func setEditingMode(_ editing: Bool) {
        gestureRecognizers?.forEach { g in
            if g is UITapGestureRecognizer {
                g.isEnabled = true
            } else {
                g.isEnabled = !editing
            }
        }
    }

    func updateTransform(offset: CGSize, scale: CGFloat) {
        gridLayer.offset = offset
        gridLayer.scale  = scale
        gridLayer.setNeedsDisplay()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        gridLayer.frame = bounds
        gridLayer.setNeedsDisplay()
    }

    @objc private func handleTap(_ g: UITapGestureRecognizer) {
        onTap?()
    }

    @objc private func handlePan(_ g: UIPanGestureRecognizer) {
        switch g.state {
        case .began:
            panStart = .zero
        case .changed:
            let t = g.translation(in: self)
            let delta = CGSize(width: t.x - panStart.width, height: t.y - panStart.height)
            panStart = CGSize(width: t.x, height: t.y)
            coordinator?.onPan(delta: delta)
        default: break
        }
    }

    @objc private func handlePinch(_ g: UIPinchGestureRecognizer) {
        switch g.state {
        case .began:
            lastPinchScale = g.scale
        case .changed:
            let delta = g.scale / lastPinchScale
            lastPinchScale = g.scale
            let midpoint: CGPoint = g.numberOfTouches == 2 ? {
                let p1 = g.location(ofTouch: 0, in: self)
                let p2 = g.location(ofTouch: 1, in: self)
                return CGPoint(x: (p1.x + p2.x) / 2, y: (p1.y + p2.y) / 2)
            }() : CGPoint(x: bounds.midX, y: bounds.midY)
            coordinator?.onPinch(delta: delta, midpoint: midpoint)
        case .ended, .cancelled:
            lastPinchScale = 1.0
        default: break
        }
    }
}

extension InfiniteCanvasUIView: UIGestureRecognizerDelegate {
    func gestureRecognizer(
        _ g: UIGestureRecognizer,
        shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer
    ) -> Bool { true }
}
