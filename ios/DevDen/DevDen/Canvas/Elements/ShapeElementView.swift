//
//  ShapeElementView.swift
//  DevDen
//
//  Created by Kartik Kaushik on 16/03/26.
//

import SwiftUI

struct ShapeElementView: View {
    @Binding var element: CanvasElement
    @FocusState.Binding var focusedBox: UUID?
    @State private var selectionState: TextBoxSelectionState = .deselected
    @GestureState private var dragOffset: CGSize = .zero
    
    var isFocused: Bool { focusedBox == element.id }
    
    // Extract ShapeContent
    var shapeContent: ShapeContent {
        if case .shape(let content) = element.content {
            return content
        }
        return ShapeContent(shapeType: .rectangle, fillColor: "#FFFFFF", strokeColor: "#000000", strokeWidth: 2, opacity: 1.0, label: nil)
    }
    
    let handleSize: CGFloat = 10
    
    var body: some View {
        ZStack {
            // Render the actual shape
            shapeView
                .frame(width: element.size.width, height: element.size.height)
                .opacity(shapeContent.opacity)
            
            // Accent outline when selected
            if selectionState == .selected {
                Rectangle()
                    .strokeBorder(Color.accentColor.opacity(0.8), lineWidth: 1.5)
                    .frame(width: element.size.width + 10, height: element.size.height + 10)
            }
            
            // Selection Handles
            if selectionState == .selected {
                ForEach(handlePositions, id: \.name) { handle in
                    Circle()
                        .fill(Color.white)
                        .overlay(
                            Circle()
                                .strokeBorder(Color.accentColor, lineWidth: 1.5)
                        )
                        .frame(width: handleSize, height: handleSize)
                        .shadow(color: Color.black.opacity(0.2), radius: 2, y: 1)
                        .offset(x: handle.offset.width, y: handle.offset.height)
                        .gesture(
                            DragGesture()
                                .onChanged { value in
                                    resizeElement(handle: handle.name, translation: value.translation)
                                }
                        )
                }
            }
        }
        .position(
            x: element.position.x + dragOffset.width,
            y: element.position.y + dragOffset.height
        )
        // Drag to move
        .gesture(
            selectionState != .editing ?
            DragGesture()
                .updating($dragOffset) { value, state, _ in
                    state = value.translation
                }
                .onEnded { value in
                    element.position.x += value.translation.width
                    element.position.y += value.translation.height
                }
            : nil
        )
        // Single tap -> select
        .simultaneousGesture(
            TapGesture()
                .onEnded {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectionState = .selected
                        focusedBox = element.id
                    }
                }
        )
        // Sync focus state
        .onChange(of: isFocused) { oldValue, newValue in
            withAnimation(.easeInOut(duration: 0.2)) {
                if newValue {
                    selectionState = .selected
                } else {
                    selectionState = .deselected
                }
            }
        }
    }
    
    @ViewBuilder
    var shapeView: some View {
        let fill = Color(hex: shapeContent.fillColor) ?? .white
        let stroke = Color(hex: shapeContent.strokeColor) ?? .black
        let lineWidth = shapeContent.strokeWidth
        
        switch shapeContent.shapeType {
        case .rectangle:
            RoundedRectangle(cornerRadius: 8)
                .fill(fill)
                .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(stroke, lineWidth: lineWidth))
        case .circle:
            Circle()
                .fill(fill)
                .overlay(Circle().strokeBorder(stroke, lineWidth: lineWidth))
        case .triangle:
            TriangleShape()
                .fill(fill)
                .overlay(TriangleShape().stroke(stroke, lineWidth: lineWidth))
        case .diamond:
            DiamondShape()
                .fill(fill)
                .overlay(DiamondShape().stroke(stroke, lineWidth: lineWidth))
        }
    }
    
    // MARK: - Handlers & Resizing
    
    struct HandleInfo {
        let name: String
        let offset: CGSize
    }
    
    var handlePositions: [HandleInfo] {
        let w = element.size.width / 2 + 5
        let h = element.size.height / 2 + 5
        return [
            HandleInfo(name: "topLeft",     offset: CGSize(width: -w, height: -h)),
            HandleInfo(name: "topRight",    offset: CGSize(width:  w, height: -h)),
            HandleInfo(name: "bottomLeft",  offset: CGSize(width: -w, height:  h)),
            HandleInfo(name: "bottomRight", offset: CGSize(width:  w, height:  h))
        ]
    }
    
    func resizeElement(handle: String, translation: CGSize) {
        let minW: CGFloat = 30
        let minH: CGFloat = 30
        
        switch handle {
        case "topLeft":
            element.size.width  = max(minW, element.size.width  - translation.width)
            element.size.height = max(minH, element.size.height - translation.height)
        case "topRight":
            element.size.width  = max(minW, element.size.width  + translation.width)
            element.size.height = max(minH, element.size.height - translation.height)
        case "bottomLeft":
            element.size.width  = max(minW, element.size.width  - translation.width)
            element.size.height = max(minH, element.size.height + translation.height)
        case "bottomRight":
            element.size.width  = max(minW, element.size.width  + translation.width)
            element.size.height = max(minH, element.size.height + translation.height)
        default: break
        }
    }
}

// MARK: - Custom Path Shapes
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

// Helper to init Color from hex
extension Color {
    init?(hex: String) {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")

        var rgb: UInt64 = 0

        guard Scanner(string: hexSanitized).scanHexInt64(&rgb) else { return nil }

        self.init(
            red: Double((rgb & 0xFF0000) >> 16) / 255.0,
            green: Double((rgb & 0x00FF00) >> 8) / 255.0,
            blue: Double(rgb & 0x0000FF) / 255.0
        )
    }
}
