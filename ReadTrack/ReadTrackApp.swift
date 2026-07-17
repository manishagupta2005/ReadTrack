//
//  ReadTrackApp.swift
//  ReadTrack
//
//  Created by Manisha on 16/07/26.
//

import SwiftUI

@main
struct ReadTrackApp: App {

    @State private var store: ArticleStore
    @State private var timerService: ReadingTimerService
    @Environment(\.scenePhase) private var scenePhase

    init() {
        let s = ArticleStore()
        _store = State(initialValue: s)
        _timerService = State(initialValue: ReadingTimerService(store: s))
    }

    var body: some Scene {
        WindowGroup {
            ContentView(store: store, timerService: timerService)
                .onChange(of: scenePhase) { _, newPhase in
                    if newPhase == .active {
                        store.mergeWithDisk()
                    }
                    timerService.handleScenePhase(newPhase)
                }
        }
    }
}
