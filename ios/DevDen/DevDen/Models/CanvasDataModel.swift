//
//  CanvasDataModel.swift
//  DevDen
//
//  Created by Kartik Kaushik on 16/03/26.
//

import Foundation
import SwiftUI

// ============================================================
// CANVAS
// ============================================================
struct Canvas: Identifiable {
    let id: UUID
    var title: String
    let creatorId: UUID
    let createdAt: Date
    var updatedAt: Date
    var isLive: Bool
    var visibility: CanvasVisibility
    var thumbnailSnapshot: URL?
    var stepCount: Int
    var tags: [String]
    var scribbleData: Data?
}

enum CanvasVisibility {
    case `private`, squad, `public`
}

// ============================================================
// CANVAS ELEMENT
// ============================================================
struct CanvasElement: Identifiable {
    let id: UUID
    let canvasId: UUID
    var type: ElementType
    var position: CGPoint
    var size: CGSize
    var zIndex: Int
    var isLocked: Bool
    let createdBy: UUID
    let createdAt: Date
    var content: ElementContent
}

enum ElementType {
    case array, node, buffer, table, text, arrow, codeSnippet, shape
}

// ============================================================
// ELEMENT CONTENT
// ============================================================
enum ElementContent {
    case array(ArrayContent)
    case node(NodeContent)
    case buffer(BufferContent)
    case table(TableContent)
    case text(TextContent)
    case arrow(ArrowContent)
    case codeSnippet(CodeSnippetContent)
    case shape(ShapeContent)
}

struct ArrayContent {
    var values: [String]
    var is2D: Bool
    var rows: Int?
    var cols: Int?
    var highlightedIndices: [Int]
    var pointers: [ArrayPointer]
}

struct ArrayPointer {
    var index: Int
    var label: String
    var color: String
}

struct NodeContent {
    var label: String
    var subLabel: String?
    var isHighlighted: Bool
    var highlightColor: String?
    var connectors: [Connector]
}

struct Connector: Identifiable {
    let id: UUID
    var toNodeId: UUID
    var label: String?
    var style: ConnectorStyle
    var isHighlighted: Bool
}

enum ConnectorStyle {
    case directed, undirected, bidirectional
}

struct BufferContent {
    var values: [String]
    var type: BufferType
    var highlightedIndices: [Int]
    var topIndex: Int?
    var frontIndex: Int?
    var rearIndex: Int?
}

enum BufferType {
    case stack, queue, dequeue
}

struct TableContent {
    var entries: [TableEntry]
    var keyLabel: String
    var valueLabel: String
    var highlightedKeys: [String]
}

struct TableEntry: Identifiable {
    let id: UUID
    var key: String
    var value: String
    var isHighlighted: Bool
}

struct TextContent {
    var text: String
    var fontSize: CGFloat
    var fontWeight: String
    var color: String
    var alignment: String
}

struct ArrowContent {
    var fromPoint: CGPoint
    var toPoint: CGPoint
    var label: String?
    var style: ConnectorStyle
    var color: String
}

struct ShapeContent {
    var shapeType: ShapeType
    var fillColor: String
    var strokeColor: String
    var strokeWidth: CGFloat
    var opacity: Double                     // 0.0 - 1.0, useful for highlight overlays
    var label: String?                      // optional text inside shape
}

enum ShapeType: CaseIterable {
    case rectangle
    case circle
    case triangle
    case diamond                         
}

struct CodeSnippetContent {
    var code: String
    var language: CodeLanguage
    var highlightedLines: [Int]
    var title: String?
}

enum CodeLanguage {
    case swift, java, python, cpp
}

// ============================================================
// CANVAS STEP
// ============================================================
struct CanvasStep: Identifiable {
    let id: UUID
    let canvasId: UUID
    var stepNumber: Int
    var viewportRect: CGRect
    var annotation: String?
    var capturedAt: Date
    var capturedBy: UUID
}

// ============================================================
// CANVAS OPERATION
// ============================================================
struct CanvasOperation: Identifiable {
    let id: UUID
    let canvasId: UUID
    let sessionId: UUID
    let userId: UUID
    let clientTimestamp: Date
    var serverTimestamp: Date?
    var sequenceNumber: Int?
    let operationType: OperationType
    let targetElementId: UUID?
    var delta: [String: String]     
}

enum OperationType {
    case addElement
    case moveElement
    case editElement
    case deleteElement
    case addConnector
    case removeConnector
    case highlightElement
    case updateCursor
    case addStep
}

// ============================================================
// CANVAS SESSION
// ============================================================
struct CanvasSession: Identifiable {
    let id: UUID
    let canvasId: UUID
    let hostUserId: UUID
    var activeParticipants: [SessionParticipant]
    let startedAt: Date
    var endedAt: Date?
    var lastSequenceNumber: Int
    var operationCount: Int
}

struct SessionParticipant: Identifiable {
    let id: UUID
    let userId: UUID
    var cursorPosition: CGPoint?
    var joinedAt: Date
    var isViewer: Bool
}



struct CanvasTextBox: Identifiable {
    let id = UUID()
    var attributedText: AttributedString
    var position: CGPoint
    var size: CGSize
    var alignment: TextAlignment
}
