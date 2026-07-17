//
//  ReadingTimerService.swift
//  ReadTrack
//
//  Created by Manisha on 16/07/26.
//

import SwiftUI

@Observable
final class ReadingTimerService {

    var isRunning = false
    var currentArticleID: UUID?
    var currentSessionTime: TimeInterval = 0

    private var timerTask: Task<Void, Never>?
    private var lastTickTime: CFAbsoluteTime = 0
    private let store: ArticleStore

    init(store: ArticleStore) {
        self.store = store
    }

    func startReading(articleID: UUID) {
        stopReading()
        currentArticleID = articleID
        currentSessionTime = 0
        resumeTimer()
    }

    func stopReading() {
        pauseTimer()
        currentArticleID = nil
        currentSessionTime = 0
    }

    func handleScenePhase(_ phase: ScenePhase) {
        switch phase {
        case .active:
            if currentArticleID != nil {
                store.mergeWithDisk()
                resumeTimer()
            }
        case .inactive, .background:
            if isRunning { pauseTimer() }
        @unknown default:
            break
        }
    }

    private func resumeTimer() {
        guard currentArticleID != nil else { return }
        lastTickTime = CFAbsoluteTimeGetCurrent()
        isRunning = true

        timerTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                guard !Task.isCancelled else { break }
                self?.tick()
            }
        }
    }

    private func pauseTimer() {
        timerTask?.cancel()
        timerTask = nil

        if currentArticleID != nil && isRunning {
            tick()
            store.saveToDisk()
        }
        isRunning = false
    }

    private func tick() {
        guard let articleID = currentArticleID else { return }

        let now = CFAbsoluteTimeGetCurrent()
        let delta = now - lastTickTime
        lastTickTime = now

        guard delta > 0, delta < 5 else { return }

        currentSessionTime += delta
        store.addReadingTime(for: articleID, delta: delta)
    }
}
