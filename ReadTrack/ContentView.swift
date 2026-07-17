//
//  ContentView.swift
//  ReadTrack
//
//  Created by Manisha on 16/07/26.
//

import SwiftUI

struct ContentView: View {

    var store: ArticleStore
    var timerService: ReadingTimerService

    var body: some View {
        ArticleListView(store: store, timerService: timerService)
    }
}
