//
//  NonLinearCanvasView.swift
//  DevDen
//
//  Created by Kartik Kaushik on 25/03/26.
//

import SwiftUI
import UIKit

struct NonLinearCanvasView: View {
    @Binding var elements: [CanvasElement]
    var onDismiss: (UIImage?) -> Void

    @State private var transform = CanvasTransformState()
    @FocusState private var selectedElementId: UUID?
    @State private var canvasSize: CGSize = .zero
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        GeometryReader { geo in
            ZStack {
                InfiniteCanvasView(
                    transform: transform,
                    isEditingMode: false,
                    onTap: { selectedElementId = nil }
                )
                edgesLayer
                nodesLayer
            }
            .ignoresSafeArea()
            .onAppear { canvasSize = geo.size }
            .onChange(of: geo.size) { _, s in canvasSize = s }
        }
        .navigationTitle("Node Editor")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button { onDismiss(generateSnapshot())
                } label:{
                    Image(systemName: "checkmark")
                }
                .buttonStyle(.glassProminent)
            }
            ToolbarItemGroup(placement: .bottomBar) {
                Spacer()
                Button {
                    addNode()
                } label: {
                    Image(systemName: "plus.circle")
                }
                Spacer()
                Button(role: .destructive) {
                    if let id = selectedElementId {
                        deleteNode(id: id)
                    }
                } label: {
                    Image(systemName: "trash")
                        .foregroundColor(selectedElementId == nil ? .primary : .red)
                }
                .disabled(selectedElementId == nil)
            }
        }
        .toolbar(.hidden, for: .tabBar)
    }

    private var edgesLayer: some View {
        ForEach(elements) { el in
            if el.type == .node, case .node(let nc) = el.content {
                ForEach(nc.connectors) { conn in
                    if let target = elements.first(where: {
                        $0.id == conn.toNodeId
                    }) {
                        Path { p in
                            p.move(to: el.position)
                            p.addLine(to: target.position)
                        }
                        .stroke(
                            conn.isHighlighted
                                ? Color.orange : Color.primary.opacity(0.3),
                            lineWidth: 2
                        )
                        .scaleEffect(transform.scale, anchor: .topLeading)
                        .offset(transform.offset)
                    }
                }
            }
        }
    }

    private var nodesLayer: some View {
        ForEach($elements) { $el in
            if el.type == .node {
                CanvasNodeView(
                    element: $el,
                    focusedBox: $selectedElementId,
                    onNodeCreate: handleNodeCreate,
                    onNodeDelete: deleteNode
                )
                .scaleEffect(transform.scale, anchor: .topLeading).offset(
                    transform.offset
                )
            }
        }
    }

    private func deleteNode(id: UUID) {
        for i in elements.indices {
            if case .node(var nc) = elements[i].content {
                nc.connectors.removeAll(where: { $0.toNodeId == id })
                elements[i].content = .node(nc)
            }
        }
        elements.removeAll(where: { $0.id == id })
        if selectedElementId == id {
            selectedElementId = nil
        }
    }

    private func addNode() {
        let nc = NodeContent(
            label: "Node",
            subLabel: nil,
            isHighlighted: false,
            highlightColor: nil,
            connectors: []
        )
        let el = CanvasElement(
            id: UUID(),
            canvasId: UUID(),
            type: .node,
            position: transform.canvasCenter(in: canvasSize),
            size: CGSize(width: 80, height: 80),
            zIndex: 0,
            isLocked: false,
            createdBy: UUID(),
            createdAt: Date(),
            content: .node(nc)
        )
        elements.append(el)
        selectedElementId = el.id
    }

    private func handleNodeCreate(fromId: UUID, pos: CGPoint) {
        // Check for cyclic linkage (if drag dropped on an existing node)
        if let targetIndex = elements.firstIndex(where: {
            let dx = $0.position.x - pos.x
            let dy = $0.position.y - pos.y
            let distSq = dx * dx + dy * dy
            return distSq < 2500 && $0.id != fromId && $0.type == .node
        }) {
            let targetId = elements[targetIndex].id
            if let i = elements.firstIndex(where: { $0.id == fromId }),
                case .node(var src) = elements[i].content
            {
                // Prevent duplicate cyclical pipes
                if !src.connectors.contains(where: { $0.toNodeId == targetId })
                {
                    src.connectors.append(
                        Connector(
                            id: UUID(),
                            toNodeId: targetId,
                            label: nil,
                            style: .directed,
                            isHighlighted: false
                        )
                    )
                    elements[i].content = .node(src)
                }
            }
            return
        }

        // Standard linear linkage (creates a new node in empty space)
        let nc = NodeContent(
            label: "Node",
            subLabel: nil,
            isHighlighted: false,
            highlightColor: nil,
            connectors: []
        )
        let el = CanvasElement(
            id: UUID(),
            canvasId: UUID(),
            type: .node,
            position: pos,
            size: CGSize(width: 80, height: 80),
            zIndex: 0,
            isLocked: false,
            createdBy: UUID(),
            createdAt: Date(),
            content: .node(nc)
        )
        if let i = elements.firstIndex(where: { $0.id == fromId }),
            case .node(var src) = elements[i].content
        {
            src.connectors.append(
                Connector(
                    id: UUID(),
                    toNodeId: el.id,
                    label: nil,
                    style: .directed,
                    isHighlighted: false
                )
            )
            elements[i].content = .node(src)
        }
        elements.append(el)
        selectedElementId = el.id
    }

    private func generateSnapshot() -> UIImage? {
        guard !elements.isEmpty else { return nil }
        var minX = CGFloat.greatestFiniteMagnitude
        var minY = CGFloat.greatestFiniteMagnitude
        var maxX = -CGFloat.greatestFiniteMagnitude
        var maxY = -CGFloat.greatestFiniteMagnitude
        for e in elements {
            let hw = e.size.width / 2
            let hh = e.size.height / 2
            minX = min(minX, e.position.x - hw)
            minY = min(minY, e.position.y - hh)
            maxX = max(maxX, e.position.x + hw)
            maxY = max(maxY, e.position.y + hh)
        }
        let pad: CGFloat = 40
        let w = maxX - minX + pad * 2
        let h = maxY - minY + pad * 2
        return UIGraphicsImageRenderer(size: CGSize(width: w, height: h)).image
        { ctx in
            let cg = ctx.cgContext
            cg.setStrokeColor(UIColor.label.withAlphaComponent(0.3).cgColor)
            cg.setLineWidth(2)
            for e in elements {
                if case .node(let nc) = e.content {
                    for c in nc.connectors {
                        if let t = elements.first(where: { $0.id == c.toNodeId }
                        ) {
                            cg.move(
                                to: CGPoint(
                                    x: e.position.x - minX + pad,
                                    y: e.position.y - minY + pad
                                )
                            )
                            cg.addLine(
                                to: CGPoint(
                                    x: t.position.x - minX + pad,
                                    y: t.position.y - minY + pad
                                )
                            )
                            cg.strokePath()
                        }
                    }
                }
            }
            for e in elements {
                if case .node(let nc) = e.content {
                    let cx = e.position.x - minX + pad
                    let cy = e.position.y - minY + pad
                    let r: CGFloat = 30
                    cg.setFillColor(
                        (nc.isHighlighted
                            ? UIColor.systemOrange
                            : UIColor.secondarySystemBackground).cgColor
                    )
                    cg.fillEllipse(
                        in: CGRect(
                            x: cx - r,
                            y: cy - r,
                            width: r * 2,
                            height: r * 2
                        )
                    )
                    cg.setStrokeColor(
                        UIColor.label.withAlphaComponent(0.4).cgColor
                    )
                    cg.setLineWidth(1.5)
                    cg.strokeEllipse(
                        in: CGRect(
                            x: cx - r,
                            y: cy - r,
                            width: r * 2,
                            height: r * 2
                        )
                    )
                    let lbl = nc.label as NSString
                    let attrs: [NSAttributedString.Key: Any] = [
                        .font: UIFont.monospacedSystemFont(
                            ofSize: 14,
                            weight: .bold
                        ),
                        .foregroundColor: nc.isHighlighted
                            ? UIColor.white : UIColor.label,
                    ]
                    let sz = lbl.size(withAttributes: attrs)
                    lbl.draw(
                        at: CGPoint(
                            x: cx - sz.width / 2,
                            y: cy - sz.height / 2
                        ),
                        withAttributes: attrs
                    )
                }
            }
        }
    }
}

