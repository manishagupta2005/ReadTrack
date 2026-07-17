//
//  MergeEngine.swift
//  ReadTrack
//
//  Created by Manisha on 16/07/26.
//

import Foundation

enum MergeRule: String, CaseIterable, Codable {
    case equal          = "Equal"
    case memoryAhead    = "Memory Ahead"
    case diskAhead      = "Disk Ahead"
    case clampedNegative = "Clamped Negative"

    var emoji: String {
        switch self {
        case .equal:          "🟢"
        case .memoryAhead:    "🔵"
        case .diskAhead:      "🟠"
        case .clampedNegative: "🔴"
        }
    }

    var explanation: String {
        switch self {
        case .equal:
            "Memory = Disk → use either"
        case .memoryAhead:
            "Memory > Disk → trust memory (unflushed session)"
        case .diskAhead:
            "Disk > Memory → trust disk (crash recovery)"
        case .clampedNegative:
            "Negative value → clamp to max(0, max(M, D))"
        }
    }
}

struct MergeLog: Identifiable {
    let id = UUID()
    let timestamp: Date
    let articleTitle: String
    let memoryValue: TimeInterval
    let diskValue: TimeInterval
    let resolvedValue: TimeInterval
    let rule: MergeRule
}

enum MergeEngine {

    static func merge(
        memory: TimeInterval,
        disk: TimeInterval
    ) -> (resolved: TimeInterval, rule: MergeRule) {
        if memory < 0 || disk < 0 {
            let resolved = max(0, max(memory, disk))
            return (resolved, .clampedNegative)
        }

        if abs(memory - disk) < 0.001 {
            return (memory, .equal)
        }

        if memory > disk {
            return (memory, .memoryAhead)
        }

        return (disk, .diskAhead)
    }
}
