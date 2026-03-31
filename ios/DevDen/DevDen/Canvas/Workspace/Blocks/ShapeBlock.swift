//
//  ShapeBlock.swift
//  DevDen
//
//  Created by Kartik Kaushik on 25/03/26.
//

import SwiftUI

struct ShapeBlockView: View {
    @Bindable var block: StructuredBlock
    var isFocused: Bool
    var onFocus: () -> Void
    var selectedShapeType: ShapeType

    @State private var shapeScale: CGFloat = 1.0
    @GestureState private var magnifyBy: CGFloat = 1.0

    @State private var canvasHeight: CGFloat = 600
    @State private var editingShapeId: UUID?
    @FocusState private var isShapeTextFieldFocused: Bool

    @State private var activeDragLine: (start: CGPoint, end: CGPoint)?

    var body: some View {
        ZStack(alignment: .topTrailing) {
            ZStack {
                Color.primary.opacity(0.02)

                connectorsLayer
                    .scaleEffect(shapeScale * magnifyBy)

                shapesLayer
                    .scaleEffect(shapeScale * magnifyBy)

                if block.shapes.isEmpty && isFocused {
                    Text("Tap gently to place shapes")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
                
                if let line = activeDragLine {
                    Path { path in
                        path.move(to: line.start)
                        path.addLine(to: line.end)
                    }
                    .stroke(Color.primary.opacity(0.6), style: StrokeStyle(lineWidth: 2, dash: [5]))
                }
            }
            .frame(height: canvasHeight)
            .clipped()
            .contentShape(Rectangle())
            .onTapGesture { location in
                onFocus()
                if editingShapeId != nil {
                    editingShapeId = nil
                } else if isFocused {
                    let adjusted = location
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        block.shapes.append(PlacedShape(shapeType: selectedShapeType, position: adjusted))
                    }
                    if location.y > canvasHeight - 150 {
                        withAnimation {
                            let needed = canvasHeight + 400
                            if needed < 15000 { canvasHeight = needed }
                        }
                    }
                }
            }
            .gesture(
                MagnifyGesture()
                    .updating($magnifyBy) { value, state, _ in
                        state = value.magnification
                    }
                    .onEnded { value in
                        shapeScale *= value.magnification
                    }
            )

            // No distinct placement button rendering required. 
        }
        .onChange(of: isFocused) { _, focused in
            if !focused {
                editingShapeId = nil
                activeDragLine = nil
            }
        }
    }

    private var connectorsLayer: some View {
        ForEach(block.shapeConnectors) { connector in
            if let startShape = block.shapes.first(where: { $0.id == connector.startShapeId }),
               let endShape = block.shapes.first(where: { $0.id == connector.endShapeId }) {
                
                // Calculate line inset from boundaries so it visually attaches to edges
                let dx = endShape.position.x - startShape.position.x
                let dy = endShape.position.y - startShape.position.y
                let dist = max(sqrt(dx*dx + dy*dy), 0.001)
                
                let startRadius = min(startShape.size.width, startShape.size.height) / 2 + 5
                let endRadius = min(endShape.size.width, endShape.size.height) / 2 + 5
                
                let sx = startShape.position.x + (dx / dist) * startRadius
                let sy = startShape.position.y + (dy / dist) * startRadius
                
                let ex = endShape.position.x - (dx / dist) * endRadius
                let ey = endShape.position.y - (dy / dist) * endRadius

                if dist > (startRadius + endRadius) {
                    Path { path in
                        path.move(to: CGPoint(x: sx, y: sy))
                        path.addLine(to: CGPoint(x: ex, y: ey))
                    }
                    .stroke(Color.primary.opacity(0.8), lineWidth: 2)
                    
                    // Arrowhead calculation
                    Path { path in
                        let arrowLength: CGFloat = 10
                        let arrowAngle: CGFloat = .pi / 6
                        let lineAngle = atan2(dy, dx)
                        
                        let pt1x = ex - arrowLength * cos(lineAngle - arrowAngle)
                        let pt1y = ey - arrowLength * sin(lineAngle - arrowAngle)
                        let pt2x = ex - arrowLength * cos(lineAngle + arrowAngle)
                        let pt2y = ey - arrowLength * sin(lineAngle + arrowAngle)
                        
                        path.move(to: CGPoint(x: ex, y: ey))
                        path.addLine(to: CGPoint(x: pt1x, y: pt1y))
                        path.addLine(to: CGPoint(x: pt2x, y: pt2y))
                        path.closeSubpath()
                    }
                    .fill(Color.primary.opacity(0.8))
                }
            }
        }
    }

    private var shapesLayer: some View {
        ForEach(block.shapes) { shape in
            shapeView(for: shape)
                .frame(width: shape.size.width, height: shape.size.height)
                .position(shape.position)
                .gesture(
                    DragGesture()
                        .onChanged { v in
                            if let i = block.shapes.firstIndex(where: { $0.id == shape.id }) {
                                let adjustedY = v.location.y
                                block.shapes[i].position = CGPoint(
                                    x: v.location.x,
                                    y: adjustedY
                                )
                                if v.location.y > canvasHeight - 150 {
                                    withAnimation {
                                        let needed = canvasHeight + 400
                                        if needed < 15000 { canvasHeight = needed }
                                    }
                                }
                            }
                        }
                )
        }
    }

    @ViewBuilder
    private func shapeView(for shape: PlacedShape) -> some View {
        let stroke = Color.primary.opacity(0.6)
        let fill = Color.orange.opacity(0.15)
        ZStack {
            switch shape.shapeType {
            case .rectangle: RoundedRectangle(cornerRadius: 6).fill(fill).overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(stroke, lineWidth: 1.5))
            case .circle:    Circle().fill(fill).overlay(Circle().strokeBorder(stroke, lineWidth: 1.5))
            case .triangle:  TriangleShape().fill(fill).overlay(TriangleShape().stroke(stroke, lineWidth: 1.5))
            case .diamond:   DiamondShape().fill(fill).overlay(DiamondShape().stroke(stroke, lineWidth: 1.5))
            }

            if editingShapeId == shape.id {
                if let i = block.shapes.firstIndex(where: { $0.id == shape.id }) {
                    TextField("Text", text: Binding(
                        get: { block.shapes[i].text },
                        set: { block.shapes[i].text = $0 }
                    ), axis: .vertical)
                    .multilineTextAlignment(.center)
                    .font(.body.weight(.medium))
                    .foregroundStyle(.primary)
                    .padding(8)
                    .focused($isShapeTextFieldFocused)
                    .onAppear { isShapeTextFieldFocused = true }
                }
            } else if !shape.text.isEmpty {
                Text(shape.text)
                    .multilineTextAlignment(.center)
                    .font(.body.weight(.medium))
                    .foregroundStyle(.primary)
                    .padding(8)
            }

            if editingShapeId == shape.id {
                let edges: [(Double, CGFloat, CGFloat)] = [
                    (0, shape.size.width / 2 + 16, 0),        // Right
                    (90, 0, shape.size.height / 2 + 16),      // Bottom
                    (180, -shape.size.width / 2 - 16, 0),     // Left
                    (270, 0, -shape.size.height / 2 - 16)     // Top
                ]
                
                ForEach(edges, id: \.0) { deg, xPos, yPos in
                    
                    Circle()
                        .strokeBorder(Color.orange, lineWidth: 2)
                        .background(Circle().fill(Color(UIColor.systemBackground)))
                        .frame(width: 14, height: 14)
                        .offset(x: xPos, y: yPos)
                        .gesture(
                            DragGesture(coordinateSpace: .local)
                                .onChanged { value in
                                    let start = shape.position
                                    let end = CGPoint(x: shape.position.x + xPos + value.translation.width,
                                                      y: shape.position.y + yPos + value.translation.height)
                                    activeDragLine = (start, end)
                                    
                                    if end.y > canvasHeight - 150 {
                                        withAnimation {
                                            let needed = canvasHeight + 400
                                            if needed < 15000 { canvasHeight = needed }
                                        }
                                    }
                                }
                                .onEnded { value in
                                    let end = CGPoint(x: shape.position.x + xPos + value.translation.width,
                                                      y: shape.position.y + yPos + value.translation.height)
                                    handleShapeLink(fromShapeId: shape.id, targetPos: end)
                                    activeDragLine = nil
                                }
                        )
                }
            }
        }
        .onTapGesture(count: 2) {
            onFocus()
            editingShapeId = shape.id
        }
        .onTapGesture {
            onFocus()
            editingShapeId = shape.id
        }
    }
    
    private func handleShapeLink(fromShapeId: UUID, targetPos: CGPoint) {
        if let targetIndex = block.shapes.firstIndex(where: {
            let dx = $0.position.x - targetPos.x
            let dy = $0.position.y - targetPos.y
            let distSq = dx * dx + dy * dy
            return distSq < 3600 && $0.id != fromShapeId // 60pt intersection radius
        }) {
            let targetId = block.shapes[targetIndex].id
            
            if !block.shapeConnectors.contains(where: { $0.startShapeId == fromShapeId && $0.endShapeId == targetId }) {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    block.shapeConnectors.append(ShapeConnector(startShapeId: fromShapeId, endShapeId: targetId))
                }
            }
        }
    }
}
