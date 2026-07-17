//
//  ArticleStore.swift
//  ReadTrack
//
//  Created by Manisha on 16/07/26.
//

import Foundation
import SwiftUI

@Observable
final class ArticleStore {

    static let appGroupID = "group.in.galgotias.ReadTrack"

    var articles: [Article] = []
    private(set) var diskSnapshot: [Article] = []
    var mergeLogs: [MergeLog] = []
    private let maxMergeLogs = 50
    private let fileURL: URL

    init() {
        let sharedDir: URL
        if let groupURL = FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: Self.appGroupID
        ) {
            sharedDir = groupURL
        } else {
            let appSupport = FileManager.default.urls(
                for: .applicationSupportDirectory,
                in: .userDomainMask
            ).first!
            sharedDir = appSupport.appendingPathComponent("ReadTrack", isDirectory: true)
        }
        try? FileManager.default.createDirectory(at: sharedDir, withIntermediateDirectories: true)
        fileURL = sharedDir.appendingPathComponent("articles.json")

        Self.migrateIfNeeded(to: fileURL)

        let loaded = Self.loadFromFile(fileURL)

        if loaded.isEmpty {
            let samples = [
                Article(
                    url: URL(string: "https://en.wikipedia.org/wiki/Speed_reading")!,
                    title: "Speed Reading",
                    description: "Techniques for increasing reading speed while maintaining comprehension and retention of information.",
                    accumulatedReadingTime: 342
                ),
                Article(
                    url: URL(string: "https://en.wikipedia.org/wiki/Reading_(process)")!,
                    title: "How Reading Rewires Your Brain",
                    description: "The cognitive process of decoding symbols to derive meaning and how it reshapes neural pathways.",
                    accumulatedReadingTime: 187
                ),
                Article(
                    url: URL(string: "https://en.wikipedia.org/wiki/How_to_Read_a_Book")!,
                    title: "How to Read a Book a Week",
                    description: "Practical strategies for accelerating your reading habit and finishing one book every seven days.",
                    accumulatedReadingTime: 95
                ),
                Article(
                    url: URL(string: "https://en.wikipedia.org/wiki/Reading_comprehension")!,
                    title: "The Art of Reading",
                    description: "Understanding reading comprehension and the skills that transform passive reading into active learning.",
                    accumulatedReadingTime: 0
                ),
            ]
            articles = samples
            diskSnapshot = samples
            saveToDisk()
        } else {
            articles = loaded
            diskSnapshot = loaded
        }
    }

    func addArticle(_ article: Article) {
        articles.append(article)
        saveToDisk()
    }

    func deleteArticle(at offsets: IndexSet) {
        let ids = offsets.map { articles[$0].id }
        articles.remove(atOffsets: offsets)
        diskSnapshot.removeAll { ids.contains($0.id) }
        saveToDisk()
    }

    func deleteArticle(id: UUID) {
        articles.removeAll { $0.id == id }
        diskSnapshot.removeAll { $0.id == id }
        saveToDisk()
    }

    func deleteArticles(ids: Set<UUID>) {
        articles.removeAll { ids.contains($0.id) }
        diskSnapshot.removeAll { ids.contains($0.id) }
        saveToDisk()
    }

    func togglePin(for ids: Set<UUID>, to pinned: Bool) {
        for i in articles.indices where ids.contains(articles[i].id) {
            articles[i].isPinned = pinned
        }
        for i in diskSnapshot.indices where ids.contains(diskSnapshot[i].id) {
            diskSnapshot[i].isPinned = pinned
        }
        saveToDisk()
    }

    func updateScrollPosition(for articleID: UUID, offset: Double, elementIndex: Int = -1) {
        guard let idx = articles.firstIndex(where: { $0.id == articleID }) else { return }
        if abs(articles[idx].scrollPosition - offset) > 2 {
            articles[idx].scrollPosition = offset
            if elementIndex >= 0 {
                articles[idx].lastReadElementIndex = elementIndex
            }
            if let diskIdx = diskSnapshot.firstIndex(where: { $0.id == articleID }) {
                diskSnapshot[diskIdx].scrollPosition = offset
                if elementIndex >= 0 {
                    diskSnapshot[diskIdx].lastReadElementIndex = elementIndex
                }
            }
        }
    }

    func addReadingTime(for articleID: UUID, delta: TimeInterval) {
        guard let idx = articles.firstIndex(where: { $0.id == articleID }) else { return }

        let newMemoryTime = articles[idx].accumulatedReadingTime + delta
        let diskTime = diskSnapshot.first { $0.id == articleID }?.accumulatedReadingTime ?? 0

        let (resolved, rule) = MergeEngine.merge(memory: newMemoryTime, disk: diskTime)
        articles[idx].accumulatedReadingTime = resolved

        appendLog(
            title: articles[idx].title,
            memory: newMemoryTime,
            disk: diskTime,
            resolved: resolved,
            rule: rule
        )
        saveToDisk()
    }

    func mergeWithDisk() {
        let freshDisk = Self.loadFromFile(fileURL)
        diskSnapshot = freshDisk

        for i in articles.indices {
            let memTime = articles[i].accumulatedReadingTime
            let diskTime = freshDisk.first { $0.id == articles[i].id }?.accumulatedReadingTime ?? 0

            let (resolved, rule) = MergeEngine.merge(memory: memTime, disk: diskTime)
            articles[i].accumulatedReadingTime = resolved

            appendLog(
                title: articles[i].title,
                memory: memTime,
                disk: diskTime,
                resolved: resolved,
                rule: rule
            )
        }

        for diskArticle in freshDisk where !articles.contains(where: { $0.id == diskArticle.id }) {
            articles.append(diskArticle)
        }
        saveToDisk()
    }

    func saveToDisk() {
        do {
            let data = try JSONEncoder().encode(articles)
            try data.write(to: fileURL, options: .atomic)
            diskSnapshot = articles
        } catch {
            print("[ArticleStore] save failed: \(error)")
        }
    }

    private static func loadFromFile(_ url: URL) -> [Article] {
        guard let data = try? Data(contentsOf: url) else { return [] }
        return (try? JSONDecoder().decode([Article].self, from: data)) ?? []
    }

    private static func migrateIfNeeded(to sharedURL: URL) {
        if FileManager.default.fileExists(atPath: sharedURL.path) { return }

        let appSupport = FileManager.default.urls(
            for: .applicationSupportDirectory,
            in: .userDomainMask
        ).first!
        let oldFile = appSupport
            .appendingPathComponent("ReadTrack", isDirectory: true)
            .appendingPathComponent("articles.json")

        guard FileManager.default.fileExists(atPath: oldFile.path) else { return }
        try? FileManager.default.copyItem(at: oldFile, to: sharedURL)
    }

    private func appendLog(
        title: String,
        memory: TimeInterval,
        disk: TimeInterval,
        resolved: TimeInterval,
        rule: MergeRule
    ) {
        let entry = MergeLog(
            timestamp: Date(),
            articleTitle: title,
            memoryValue: memory,
            diskValue: disk,
            resolvedValue: resolved,
            rule: rule
        )
        mergeLogs.append(entry)
        if mergeLogs.count > maxMergeLogs {
            mergeLogs.removeFirst(mergeLogs.count - maxMergeLogs)
        }
    }

    func rawDiskTime(for articleID: UUID) -> TimeInterval {
        Self.loadFromFile(fileURL)
            .first { $0.id == articleID }?
            .accumulatedReadingTime ?? 0
    }

    func corruptDiskTime(for articleID: UUID) {
        var fresh = Self.loadFromFile(fileURL)
        if let i = fresh.firstIndex(where: { $0.id == articleID }) {
            fresh[i].accumulatedReadingTime = -10
            if let data = try? JSONEncoder().encode(fresh) {
                try? data.write(to: fileURL, options: .atomic)
            }
            diskSnapshot = fresh
        }
    }

    func resetMemoryTime(for articleID: UUID) {
        if let i = articles.firstIndex(where: { $0.id == articleID }) {
            articles[i].accumulatedReadingTime = 0
        }
    }

    func forceMerge(for articleID: UUID) {
        guard let idx = articles.firstIndex(where: { $0.id == articleID }) else { return }

        let freshDisk = Self.loadFromFile(fileURL)
        let memTime = articles[idx].accumulatedReadingTime
        let diskTime = freshDisk.first { $0.id == articleID }?.accumulatedReadingTime ?? 0

        let (resolved, rule) = MergeEngine.merge(memory: memTime, disk: diskTime)
        articles[idx].accumulatedReadingTime = resolved

        appendLog(
            title: articles[idx].title,
            memory: memTime,
            disk: diskTime,
            resolved: resolved,
            rule: rule
        )
        saveToDisk()
    }
}
