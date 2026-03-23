//
//  CanvasDataStore.swift
//  DevDen
//
//  Created by Kartik Kaushik on 16/03/26.
//

import Foundation
import CoreGraphics
import Observation

// ============================================================
// MOCK IDs — reusable across store
// ============================================================
enum MockID {
    static let user1    = UUID(uuidString: "00000000-0000-0000-0000-000000000001")!
    static let user2    = UUID(uuidString: "00000000-0000-0000-0000-000000000002")!
    static let user3    = UUID(uuidString: "00000000-0000-0000-0000-000000000003")!

    static let canvas1  = UUID(uuidString: "00000000-0000-0000-0001-000000000001")!
    static let canvas2  = UUID(uuidString: "00000000-0000-0000-0001-000000000002")!
    static let canvas3  = UUID(uuidString: "00000000-0000-0000-0001-000000000003")!

    static let session1 = UUID(uuidString: "00000000-0000-0000-0002-000000000001")!
}

// ============================================================
// CANVAS MODE — used by BottomBar / CanvasView
// ============================================================
enum CanvasMode: Equatable {
    case scribble
    case textBox
    case snippet
    case elements
    case sessionChat
    case ai
}

// ============================================================
// CANVAS DATA STORE  (@Observable)
// ============================================================
@Observable
final class CanvasDataStore {

    var canvases: [Canvas] = []
    var elements: [UUID: [CanvasElement]] = [:]   // canvasId → elements
    var steps: [UUID: [CanvasStep]] = [:]         // canvasId → steps
    var sessions: [CanvasSession] = []
    var operations: [CanvasOperation] = []

    init() {
        canvases   = Self.mockCanvases()
        elements   = Self.mockElements()
        steps      = Self.mockSteps()
        sessions   = Self.mockSessions()
        operations = Self.mockOperations()
    }

    // MARK: - Convenience Helpers

    func canvas(for id: UUID) -> Canvas? {
        canvases.first { $0.id == id }
    }

    func elements(for canvasId: UUID) -> [CanvasElement] {
        elements[canvasId] ?? []
    }

    func addElement(to canvasId: UUID, element: CanvasElement) {
        elements[canvasId, default: []].append(element)
    }

    func removeElement(id: UUID, from canvasId: UUID) {
        elements[canvasId]?.removeAll { $0.id == id }
    }

    func updateElement(_ updated: CanvasElement, in canvasId: UUID) {
        guard let idx = elements[canvasId]?.firstIndex(where: { $0.id == updated.id }) else { return }
        elements[canvasId]?[idx] = updated
    }
}

// ============================================================
// MOCK CANVASES
// ============================================================
extension CanvasDataStore {

    static func mockCanvases() -> [Canvas] {[
        Canvas(
            id: MockID.canvas1,
            title: "Two Sum — HashMap Approach",
            creatorId: MockID.user1,
            createdAt: .distantPast,
            updatedAt: Date(),
            isLive: false,
            visibility: .public,
            thumbnailSnapshot: nil,
            stepCount: 3,
            tags: ["arrays", "hashmap", "two-pointers"],
            scribbleData: nil
        ),
        Canvas(
            id: MockID.canvas2,
            title: "Linked List Reversal",
            creatorId: MockID.user2,
            createdAt: .distantPast,
            updatedAt: Date(),
            isLive: true,
            visibility: .squad,
            thumbnailSnapshot: nil,
            stepCount: 2,
            tags: ["linked-list", "pointers"],
            scribbleData: nil
        ),
        Canvas(
            id: MockID.canvas3,
            title: "Valid Parentheses — Stack",
            creatorId: MockID.user1,
            createdAt: .distantPast,
            updatedAt: Date(),
            isLive: false,
            visibility: .private,
            thumbnailSnapshot: nil,
            stepCount: 0,
            tags: ["stack", "strings"],
            scribbleData: nil
        )
    ]}
}

// ============================================================
// MOCK ELEMENTS
// ============================================================
extension CanvasDataStore {

    static func mockElements() -> [UUID: [CanvasElement]] {[
        MockID.canvas1: canvas1Elements(),
        MockID.canvas2: canvas2Elements(),
        MockID.canvas3: canvas3Elements()
    ]}

    // Canvas 1 — Two Sum: array + hashmap + code snippet + labels
    static func canvas1Elements() -> [CanvasElement] {[
        CanvasElement(
            id: UUID(),
            canvasId: MockID.canvas1,
            type: .array,
            position: CGPoint(x: 40, y: 80),
            size: CGSize(width: 280, height: 60),
            zIndex: 1,
            isLocked: false,
            createdBy: MockID.user1,
            createdAt: .distantPast,
            content: .array(ArrayContent(
                values: ["2", "7", "11", "15"],
                is2D: false,
                rows: nil,
                cols: nil,
                highlightedIndices: [0, 1],
                pointers: [
                    ArrayPointer(index: 0, label: "i", color: "#FF6B35"),
                    ArrayPointer(index: 1, label: "j", color: "#4ECDC4")
                ]
            ))
        ),
        CanvasElement(
            id: UUID(),
            canvasId: MockID.canvas1,
            type: .table,
            position: CGPoint(x: 40, y: 200),
            size: CGSize(width: 180, height: 120),
            zIndex: 1,
            isLocked: false,
            createdBy: MockID.user1,
            createdAt: .distantPast,
            content: .table(TableContent(
                entries: [
                    TableEntry(id: UUID(), key: "2", value: "0", isHighlighted: true),
                    TableEntry(id: UUID(), key: "7", value: "1", isHighlighted: false)
                ],
                keyLabel: "Val",
                valueLabel: "Idx",
                highlightedKeys: ["2"]
            ))
        ),
        CanvasElement(
            id: UUID(),
            canvasId: MockID.canvas1,
            type: .codeSnippet,
            position: CGPoint(x: 40, y: 380),
            size: CGSize(width: 300, height: 140),
            zIndex: 1,
            isLocked: false,
            createdBy: MockID.user1,
            createdAt: .distantPast,
            content: .codeSnippet(CodeSnippetContent(
                code: """
func twoSum(_ nums: [Int], _ target: Int) -> [Int] {
    var seen: [Int: Int] = [:]
    for (i, num) in nums.enumerated() {
        if let j = seen[target - num] { return [j, i] }
        seen[num] = i
    }
    return []
}
""",
                language: .swift,
                highlightedLines: [3, 4],
                title: "TwoSum.swift"
            ))
        ),
        CanvasElement(
            id: UUID(),
            canvasId: MockID.canvas1,
            type: .text,
            position: CGPoint(x: 240, y: 210),
            size: CGSize(width: 120, height: 40),
            zIndex: 2,
            isLocked: false,
            createdBy: MockID.user1,
            createdAt: .distantPast,
            content: .text(TextContent(
                text: "target - current = complement",
                fontSize: 12,
                fontWeight: "regular",
                color: "#AAAAAA",
                alignment: "left"
            ))
        )
    ]}

    // Canvas 2 — Linked List Reversal: nodes with connectors
    static func canvas2Elements() -> [CanvasElement] {
        let n1 = UUID(), n2 = UUID(), n3 = UUID(), n4 = UUID()
        return [
            CanvasElement(
                id: n1,
                canvasId: MockID.canvas2,
                type: .node,
                position: CGPoint(x: 40, y: 100),
                size: CGSize(width: 60, height: 60),
                zIndex: 1,
                isLocked: false,
                createdBy: MockID.user2,
                createdAt: .distantPast,
                content: .node(NodeContent(
                    label: "1",
                    subLabel: nil,
                    isHighlighted: true,
                    highlightColor: "#FF6B35",
                    connectors: [Connector(id: UUID(), toNodeId: n2, label: nil, style: .directed, isHighlighted: false)]
                ))
            ),
            CanvasElement(
                id: n2,
                canvasId: MockID.canvas2,
                type: .node,
                position: CGPoint(x: 140, y: 100),
                size: CGSize(width: 60, height: 60),
                zIndex: 1,
                isLocked: false,
                createdBy: MockID.user2,
                createdAt: .distantPast,
                content: .node(NodeContent(
                    label: "2",
                    subLabel: nil,
                    isHighlighted: false,
                    highlightColor: nil,
                    connectors: [Connector(id: UUID(), toNodeId: n3, label: nil, style: .directed, isHighlighted: false)]
                ))
            ),
            CanvasElement(
                id: n3,
                canvasId: MockID.canvas2,
                type: .node,
                position: CGPoint(x: 240, y: 100),
                size: CGSize(width: 60, height: 60),
                zIndex: 1,
                isLocked: false,
                createdBy: MockID.user2,
                createdAt: .distantPast,
                content: .node(NodeContent(
                    label: "3",
                    subLabel: nil,
                    isHighlighted: false,
                    highlightColor: nil,
                    connectors: [Connector(id: UUID(), toNodeId: n4, label: nil, style: .directed, isHighlighted: false)]
                ))
            ),
            CanvasElement(
                id: n4,
                canvasId: MockID.canvas2,
                type: .node,
                position: CGPoint(x: 340, y: 100),
                size: CGSize(width: 60, height: 60),
                zIndex: 1,
                isLocked: false,
                createdBy: MockID.user2,
                createdAt: .distantPast,
                content: .node(NodeContent(
                    label: "4",
                    subLabel: "null →",
                    isHighlighted: false,
                    highlightColor: nil,
                    connectors: []
                ))
            )
        ]
    }

    // Canvas 3 — Valid Parentheses: stack + code snippet
    static func canvas3Elements() -> [CanvasElement] {[
        CanvasElement(
            id: UUID(),
            canvasId: MockID.canvas3,
            type: .buffer,
            position: CGPoint(x: 40, y: 100),
            size: CGSize(width: 80, height: 160),
            zIndex: 1,
            isLocked: false,
            createdBy: MockID.user1,
            createdAt: .distantPast,
            content: .buffer(BufferContent(
                values: ["(", "[", "{"],
                type: .stack,
                highlightedIndices: [2],
                topIndex: 2,
                frontIndex: nil,
                rearIndex: nil
            ))
        ),
        CanvasElement(
            id: UUID(),
            canvasId: MockID.canvas3,
            type: .codeSnippet,
            position: CGPoint(x: 160, y: 100),
            size: CGSize(width: 260, height: 160),
            zIndex: 1,
            isLocked: false,
            createdBy: MockID.user1,
            createdAt: .distantPast,
            content: .codeSnippet(CodeSnippetContent(
                code: """
func isValid(_ s: String) -> Bool {
    var stack: [Character] = []
    let map: [Character: Character] = [")":"(", "]":"[", "}":"{"]
    for c in s {
        if let match = map[c] {
            if stack.last != match { return false }
            stack.removeLast()
        } else { stack.append(c) }
    }
    return stack.isEmpty
}
""",
                language: .swift,
                highlightedLines: [4, 5],
                title: "ValidParentheses.swift"
            ))
        )
    ]}
}

// ============================================================
// MOCK STEPS
// ============================================================
extension CanvasDataStore {

    static func mockSteps() -> [UUID: [CanvasStep]] {[
        MockID.canvas1: [
            CanvasStep(id: UUID(), canvasId: MockID.canvas1, stepNumber: 1,
                       viewportRect: CGRect(x: 0, y: 0, width: 390, height: 200),
                       annotation: "Start: iterate through array with index i",
                       capturedAt: .distantPast, capturedBy: MockID.user1),
            CanvasStep(id: UUID(), canvasId: MockID.canvas1, stepNumber: 2,
                       viewportRect: CGRect(x: 0, y: 150, width: 390, height: 200),
                       annotation: "Check complement in hashmap",
                       capturedAt: .distantPast, capturedBy: MockID.user1),
            CanvasStep(id: UUID(), canvasId: MockID.canvas1, stepNumber: 3,
                       viewportRect: CGRect(x: 0, y: 350, width: 390, height: 200),
                       annotation: "Found! Return indices [0, 1]",
                       capturedAt: .distantPast, capturedBy: MockID.user1)
        ]
    ]}
}

// ============================================================
// MOCK SESSIONS
// ============================================================
extension CanvasDataStore {

    static func mockSessions() -> [CanvasSession] {[
        CanvasSession(
            id: MockID.session1,
            canvasId: MockID.canvas2,
            hostUserId: MockID.user2,
            activeParticipants: [
                SessionParticipant(id: UUID(), userId: MockID.user2,
                                   cursorPosition: CGPoint(x: 200, y: 150),
                                   joinedAt: .distantPast, isViewer: false),
                SessionParticipant(id: UUID(), userId: MockID.user3,
                                   cursorPosition: CGPoint(x: 120, y: 80),
                                   joinedAt: .distantPast, isViewer: true)
            ],
            startedAt: Date().addingTimeInterval(-600),
            endedAt: nil,
            lastSequenceNumber: 12,
            operationCount: 12
        )
    ]}
}

// ============================================================
// MOCK OPERATIONS
// ============================================================
extension CanvasDataStore {

    static func mockOperations() -> [CanvasOperation] {[
        CanvasOperation(
            id: UUID(), canvasId: MockID.canvas2,
            sessionId: MockID.session1, userId: MockID.user2,
            clientTimestamp: Date().addingTimeInterval(-500),
            serverTimestamp: Date().addingTimeInterval(-499),
            sequenceNumber: 1,
            operationType: .addElement,
            targetElementId: nil,
            delta: ["action": "addElement", "type": "node"]
        ),
        CanvasOperation(
            id: UUID(), canvasId: MockID.canvas2,
            sessionId: MockID.session1, userId: MockID.user2,
            clientTimestamp: Date().addingTimeInterval(-400),
            serverTimestamp: Date().addingTimeInterval(-399),
            sequenceNumber: 2,
            operationType: .moveElement,
            targetElementId: nil,
            delta: ["x": "140", "y": "100"]
        ),
        CanvasOperation(
            id: UUID(), canvasId: MockID.canvas2,
            sessionId: MockID.session1, userId: MockID.user3,
            clientTimestamp: Date().addingTimeInterval(-300),
            serverTimestamp: Date().addingTimeInterval(-299),
            sequenceNumber: 3,
            operationType: .highlightElement,
            targetElementId: nil,
            delta: ["highlightColor": "#FF6B35"]
        )
    ]}
}
