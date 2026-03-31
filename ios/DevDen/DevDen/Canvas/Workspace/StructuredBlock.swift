//
//  StructuredBlock.swift
//  DevDen
//
//  Created by Kartik Kaushik on 25/03/26.
//

import SwiftUI

// MARK: - Code Language (own enum to avoid HighlightSwift collision)

enum DevCodeLanguage: String, CaseIterable {
    case swift   = "swift"
    case python  = "python"
    case java    = "java"
    case cpp     = "cpp"

    var displayName: String {
        switch self {
        case .swift:  return "Swift"
        case .python: return "Python"
        case .java:   return "Java"
        case .cpp:    return "C++"
        }
    }

    /// Maps to HighlightSwift language alias string
    var highlightAlias: String { rawValue }
}

// MARK: - Block Type

enum BlockType: String, CaseIterable, Identifiable {
    case text
    case codeSnippet
    case array
    case buffer
    case table
    case shape
    case scribble
    case stepMarker
    case ifElse
    case loop
    case nonLinear

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .text:        return "Text"
        case .codeSnippet: return "Code Snippet"
        case .array:       return "Array"
        case .buffer:      return "Buffer"
        case .table:       return "Hash Table"
        case .shape:       return "Shape"
        case .scribble:    return "Scribble"
        case .stepMarker:  return "Step Marker"
        case .ifElse:      return "If / Else"
        case .loop:        return "Loop"
        case .nonLinear:   return "Tree / Graph"
        }
    }

    var icon: String {
        switch self {
        case .text:        return "text.alignleft"
        case .codeSnippet: return "chevron.left.forwardslash.chevron.right"
        case .array:       return "square.grid.2x2"
        case .buffer:      return "tray.2"
        case .table:       return "tablecells"
        case .shape:       return "diamond"
        case .scribble:    return "scribble.variable"
        case .stepMarker:  return "arrow.right.circle"
        case .ifElse:      return "arrow.triangle.branch"
        case .loop:        return "repeat"
        case .nonLinear:   return "point.3.connected.trianglepath.dotted"
        }
    }
}

// MARK: - Structured Block Model

@Observable
final class StructuredBlock: Identifiable {
    let id: UUID
    var type: BlockType
    var order: Int

    // Text
    var attributedText: AttributedString
    var textAlignment: TextAlignment

    // Code Snippet
    var code: String
    var codeLanguage: DevCodeLanguage   // ← was CodeLanguage, now DevCodeLanguage

    // Array
    var arrayContent: ArrayContent

    // Buffer
    var bufferContent: BufferContent

    // Table
    var tableContent: TableContent

    // Shape
    var shapes: [PlacedShape]
    var shapeConnectors: [ShapeConnector]

    // Scribble
    var scribbleData: Data?

    // Step Marker
    var stepLabel: String

    // If/Else (cases-based)
    var cases: [ConditionalCase]

    // Loop
    var loopCondition: String
    var loopBlocks: [StructuredBlock]

    // Non-Linear
    var canvasElements: [CanvasElement]
    var thumbnail: UIImage?

    init(type: BlockType, order: Int = 0) {
        self.id = UUID()
        self.type = type
        self.order = order

        self.attributedText  = AttributedString("")
        self.textAlignment   = .leading
        self.code            = ""
        self.codeLanguage    = .swift          // ← DevCodeLanguage.swift, unambiguous
        self.arrayContent    = ArrayContent(values: ["", "", "", ""], is2D: false, rows: 1, cols: 4, highlightedIndices: [], pointers: [])
        self.bufferContent   = BufferContent(values: [], type: .queue, highlightedIndices: [], topIndex: nil, frontIndex: nil, rearIndex: nil)
        self.tableContent    = TableContent(entries: [], keyLabel: "Key", valueLabel: "Value", highlightedKeys: [])
        self.shapes          = []
        self.shapeConnectors = []
        self.scribbleData    = nil
        self.stepLabel       = ""
        self.cases           = [
            ConditionalCase(label: "Case 1", blocks: []),
            ConditionalCase(label: "Case 2", blocks: [])
        ]
        self.loopCondition   = "while condition"
        self.loopBlocks      = []
        self.canvasElements  = []
        self.thumbnail       = nil
    }
}

// MARK: - Conditional Case

struct ConditionalCase: Identifiable {
    let id: UUID
    var label: String
    var blocks: [StructuredBlock]

    init(label: String = "", blocks: [StructuredBlock] = []) {
        self.id     = UUID()
        self.label  = label
        self.blocks = blocks
    }
}

// MARK: - Placed Shape

struct PlacedShape: Identifiable {
    let id: UUID
    var shapeType: ShapeType
    var position: CGPoint
    var size: CGSize
    var text: String

    init(shapeType: ShapeType, position: CGPoint,
         size: CGSize = CGSize(width: 120, height: 120), text: String = "") {
        self.id        = UUID()
        self.shapeType = shapeType
        self.position  = position
        self.size      = size
        self.text      = text
    }
}

// MARK: - Shape Connector

struct ShapeConnector: Identifiable {
    let id: UUID
    var startShapeId: UUID
    var endShapeId: UUID

    init(startShapeId: UUID, endShapeId: UUID) {
        self.id           = UUID()
        self.startShapeId = startShapeId
        self.endShapeId   = endShapeId
    }
}

// MARK: - Document Model

@Observable
final class StructuredDocument {
    var title: String
    var blocks: [StructuredBlock]
    var focusedBlockId: UUID?

    init(title: String = "", blocks: [StructuredBlock]? = nil) {
        self.title  = title
        self.blocks = blocks ?? [StructuredBlock(type: .text, order: 0)]
    }

    func insertBlock(_ type: BlockType, after blockId: UUID?) {
        let newBlock = StructuredBlock(type: type)
        if let blockId {
            if recursiveInsert(newBlock: newBlock, in: &blocks, after: blockId) {
                focusedBlockId = newBlock.id
                return
            }
        }
        newBlock.order = blocks.count
        blocks.append(newBlock)
        renumberBlocks()
        focusedBlockId = newBlock.id
    }

    private func recursiveInsert(newBlock: StructuredBlock, in array: inout [StructuredBlock], after targetId: UUID) -> Bool {
        if let idx = array.firstIndex(where: { $0.id == targetId }) {
            newBlock.order = idx + 1
            array.insert(newBlock, at: idx + 1)
            for (i, b) in array.enumerated() { b.order = i }
            return true
        }
        for i in 0..<array.count {
            for j in 0..<array[i].cases.count {
                if recursiveInsert(newBlock: newBlock, in: &array[i].cases[j].blocks, after: targetId) { return true }
            }
            if recursiveInsert(newBlock: newBlock, in: &array[i].loopBlocks, after: targetId) { return true }
        }
        return false
    }

    func deleteBlock(_ blockId: UUID) {
        recursiveDelete(targetId: blockId, in: &blocks, isRoot: true)
    }

    @discardableResult
    private func recursiveDelete(targetId: UUID, in array: inout [StructuredBlock], isRoot: Bool) -> Bool {
        if let idx = array.firstIndex(where: { $0.id == targetId }) {
            if isRoot && array.count == 1 { return true }
            array.remove(at: idx)
            for (i, b) in array.enumerated() { b.order = i }
            let focusIdx = max(0, idx - 1)
            focusedBlockId = focusIdx < array.count ? array[focusIdx].id : nil
            return true
        }
        for i in 0..<array.count {
            for j in 0..<array[i].cases.count {
                if recursiveDelete(targetId: targetId, in: &array[i].cases[j].blocks, isRoot: false) { return true }
            }
            if recursiveDelete(targetId: targetId, in: &array[i].loopBlocks, isRoot: false) { return true }
        }
        return false
    }

    func moveBlock(from source: IndexSet, to destination: Int) {
        blocks.move(fromOffsets: source, toOffset: destination)
        renumberBlocks()
    }

    private func renumberBlocks() {
        for (i, block) in blocks.enumerated() { block.order = i }
    }

    func stepNumber(for block: StructuredBlock) -> Int {
        let stepBlocks = blocks.filter { $0.type == .stepMarker }
        return (stepBlocks.firstIndex(where: { $0.id == block.id }) ?? -1) + 1
    }
}
