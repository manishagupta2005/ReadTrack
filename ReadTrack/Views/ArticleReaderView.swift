//
//  ArticleReaderView.swift
//  ReadTrack
//
//  Created by Manisha on 16/07/26.
//

import SwiftUI

struct ArticleReaderView: View {

    let article: Article
    var store: ArticleStore
    var timerService: ReadingTimerService

    @Environment(\.colorScheme) private var colorScheme
    @State private var showResumeBanner = false

    private var hasReadingProgress: Bool {
        article.scrollPosition > 0 || article.lastReadElementIndex >= 0
    }

    var body: some View {
        ZStack(alignment: .top) {
            WebViewRepresentable(
                url: article.url,
                initialScrollPosition: article.scrollPosition,
                initialElementIndex: article.lastReadElementIndex
            ) { scrollY, elementIndex in
                store.updateScrollPosition(for: article.id, offset: scrollY, elementIndex: elementIndex)
            } onDidRestore: { wasRestored in
                if wasRestored {
                    withAnimation(.easeOut(duration: 0.35)) {
                        showResumeBanner = true
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.8) {
                        withAnimation(.easeIn(duration: 0.4)) {
                            showResumeBanner = false
                        }
                    }
                }
            }
            .ignoresSafeArea(edges: .bottom)

            if showResumeBanner {
                resumeBanner
                    .transition(.move(edge: .top).combined(with: .opacity))
            }

            VStack {
                Spacer()
                timerOverlay
            }
        }
        .navigationTitle(AppTheme.cleanConciseTitle(article.title))
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            timerService.startReading(articleID: article.id)
        }
        .onDisappear {
            timerService.stopReading()
            store.saveToDisk()
        }
    }

    private var resumeBanner: some View {
        HStack(spacing: 8) {
            Image(systemName: "bookmark.fill")
                .font(.subheadline)
                .foregroundStyle(.white)

            Text("Resumed where you left off")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.white)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 10)
        .background {
            Capsule()
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.85, green: 0.55, blue: 0.15),
                            Color(red: 0.9, green: 0.4, blue: 0.1)
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .shadow(color: .black.opacity(0.25), radius: 8, y: 4)
        }
        .padding(.top, 8)
    }

    private var timerOverlay: some View {
        HStack(spacing: 10) {
            Image(systemName: timerService.isRunning ? "play.circle.fill" : "pause.circle.fill")
                .font(.title3)
                .foregroundStyle(.white)
                .contentTransition(.symbolEffect(.replace))

            VStack(alignment: .leading, spacing: 2) {
                Text("Session")
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(.white.opacity(0.7))

                Text(AppTheme.formatReadingTime(timerService.currentSessionTime))
                    .font(.system(.subheadline, design: .monospaced, weight: .bold))
                    .foregroundStyle(.white)
                    .contentTransition(.numericText())
                    .animation(.linear(duration: 0.3), value: Int(timerService.currentSessionTime))
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text("Total")
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(.white.opacity(0.7))

                let total = store.articles
                    .first { $0.id == article.id }?
                    .accumulatedReadingTime ?? 0
                Text(AppTheme.formatReadingTime(total))
                    .font(.system(.subheadline, design: .monospaced, weight: .bold))
                    .foregroundStyle(.white)
                    .contentTransition(.numericText())
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
        .background {
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .overlay {
                    RoundedRectangle(cornerRadius: 20)
                        .fill(AppTheme.timerGradient.opacity(0.3))
                }
                .overlay {
                    RoundedRectangle(cornerRadius: 20)
                        .strokeBorder(AppTheme.timerGradient, lineWidth: 1)
                }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
    }
}
