//
//  ArticleListView.swift
//  ReadTrack
//
//  Created by Manisha on 16/07/26.
//

import SwiftUI

struct ArticleListView: View {

    var store: ArticleStore
    var timerService: ReadingTimerService

    @Environment(\.colorScheme) private var colorScheme
    @State private var showingAddSheet = false
    @State private var showingDebugPanel = false

    @State private var isSelectionMode = false
    @State private var selectedArticleIDs: Set<UUID> = []

    private var sortedArticles: [Article] {
        store.articles.sorted {
            if $0.isPinned != $1.isPinned {
                return $0.isPinned && !$1.isPinned
            }
            return $0.dateAdded > $1.dateAdded
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.backgroundGradient(for: colorScheme)
                    .ignoresSafeArea()

                if store.articles.isEmpty {
                    emptyState
                } else {
                    articleList
                }
            }
            .navigationTitle(isSelectionMode ? "\(selectedArticleIDs.count) Selected" : "ReadTrack")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    if isSelectionMode {
                        Button {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                exitSelectionMode()
                            }
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.title3)
                                .symbolRenderingMode(.hierarchical)
                                .foregroundStyle(AppTheme.secondaryText(for: colorScheme))
                        }
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    if isSelectionMode {
                        Button("Select All") {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                if selectedArticleIDs.count == store.articles.count {
                                    selectedArticleIDs.removeAll()
                                } else {
                                    selectedArticleIDs = Set(store.articles.map { $0.id })
                                }
                            }
                        }
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(Color.accentColor)
                    } else {
                        HStack(spacing: 12) {
                            Button {
                                showingDebugPanel = true
                            } label: {
                                Image(systemName: "info.circle")
                                    .font(.body)
                                    .foregroundStyle(AppTheme.secondaryText(for: colorScheme))
                            }

                            Button {
                                showingAddSheet = true
                            } label: {
                                Image(systemName: "plus")
                                    .font(.body.weight(.semibold))
                                    .foregroundStyle(Color.accentColor)
                            }
                        }
                    }
                }
            }
            .safeAreaInset(edge: .bottom) {
                if isSelectionMode {
                    selectionBottomBar
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                AddArticleSheet(store: store)
            }
            .sheet(isPresented: $showingDebugPanel) {
                DebugPanelView(store: store)
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 20) {
            Image(systemName: "book.closed.fill")
                .font(.system(size: 64))
                .foregroundStyle(Color.accentColor.opacity(0.4))

            Text("No Articles Yet")
                .font(.title2.weight(.semibold))
                .foregroundStyle(AppTheme.primaryText(for: colorScheme))

            Text("Tap  ＋  to save your first article")
                .font(.subheadline)
                .foregroundStyle(AppTheme.secondaryText(for: colorScheme))
        }
        .padding()
    }

    private var articleList: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Track your reading")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(AppTheme.secondaryText(for: colorScheme))
                    .padding(.horizontal, 4)
                    .padding(.top, -14)
                    .padding(.bottom, 4)

                LazyVStack(spacing: 12) {
                    ForEach(sortedArticles) { article in
                        if isSelectionMode {
                            HStack(spacing: 12) {
                                Image(systemName: selectedArticleIDs.contains(article.id) ? "checkmark.circle.fill" : "circle")
                                    .font(.title2)
                                    .foregroundStyle(selectedArticleIDs.contains(article.id) ? Color.accentColor : AppTheme.secondaryText(for: colorScheme).opacity(0.5))
                                    .contentTransition(.symbolEffect(.replace))

                                ArticleCard(article: article, colorScheme: colorScheme)
                            }
                            .contentShape(Rectangle())
                            .onTapGesture {
                                withAnimation(.easeInOut(duration: 0.15)) {
                                    if selectedArticleIDs.contains(article.id) {
                                        selectedArticleIDs.remove(article.id)
                                    } else {
                                        selectedArticleIDs.insert(article.id)
                                    }
                                }
                            }
                            .transition(.opacity.combined(with: .move(edge: .leading)))
                        } else {
                            NavigationLink(value: article.id) {
                                ArticleCard(article: article, colorScheme: colorScheme)
                            }
                            .simultaneousGesture(
                                LongPressGesture(minimumDuration: 0.45).onEnded { _ in
                                    let generator = UIImpactFeedbackGenerator(style: .medium)
                                    generator.impactOccurred()
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        isSelectionMode = true
                                        selectedArticleIDs = [article.id]
                                    }
                                }
                            )
                            .contextMenu {
                                Button {
                                    withAnimation { store.togglePin(for: [article.id], to: !article.isPinned) }
                                } label: {
                                    Label(article.isPinned ? "Unpin" : "Pin", systemImage: article.isPinned ? "pin.slash" : "pin")
                                }
                                Button(role: .destructive) {
                                    withAnimation { store.deleteArticle(id: article.id) }
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                        }
                    }
                }
            }
            .padding(.horizontal)
            .padding(.top, 4)
        }
        .navigationDestination(for: UUID.self) { articleID in
            if !isSelectionMode, let article = store.articles.first(where: { $0.id == articleID }) {
                ArticleReaderView(
                    article: article,
                    store: store,
                    timerService: timerService
                )
            }
        }
    }

    private var selectionBottomBar: some View {
        HStack {
            let anyUnpinned = sortedArticles.filter { selectedArticleIDs.contains($0.id) }.contains { !$0.isPinned }
            Button {
                withAnimation(.easeInOut) {
                    store.togglePin(for: selectedArticleIDs, to: anyUnpinned)
                    exitSelectionMode()
                }
            } label: {
                VStack(spacing: 4) {
                    Image(systemName: anyUnpinned ? "pin.fill" : "pin.slash.fill")
                        .font(.title3)
                    Text(anyUnpinned ? "Pin" : "Unpin")
                        .font(.caption2.weight(.medium))
                }
                .foregroundStyle(Color.accentColor)
            }
            .disabled(selectedArticleIDs.isEmpty)

            Spacer()

            Button {
                withAnimation(.easeInOut) {
                    store.deleteArticles(ids: selectedArticleIDs)
                    exitSelectionMode()
                }
            } label: {
                VStack(spacing: 4) {
                    Image(systemName: "trash.fill")
                        .font(.title3)
                    Text("Delete")
                        .font(.caption2.weight(.medium))
                }
                .foregroundStyle(selectedArticleIDs.isEmpty ? Color.gray.opacity(0.4) : Color.red)
            }
            .disabled(selectedArticleIDs.isEmpty)
        }
        .padding(.horizontal, 40)
        .padding(.vertical, 14)
        .background {
            Rectangle()
                .fill(colorScheme == .dark ? Color(hex: 0x1C1A17).opacity(0.85) : Color.white.opacity(0.85))
                .background(.ultraThinMaterial)
                .ignoresSafeArea(edges: .bottom)
                .overlay(alignment: .top) {
                    Divider()
                }
        }
    }

    private func exitSelectionMode() {
        isSelectionMode = false
        selectedArticleIDs.removeAll()
    }
}

struct ArticleCard: View {

    let article: Article
    let colorScheme: ColorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            VStack(alignment: .leading, spacing: 3) {
                HStack(alignment: .top, spacing: 8) {
                    if article.isPinned {
                        Image(systemName: "pin.fill")
                            .font(.subheadline)
                            .foregroundStyle(Color.accentColor)
                            .padding(.top, 2)
                    }

                    Text(AppTheme.cleanConciseTitle(article.title))
                        .font(.system(.subheadline, design: .default, weight: .semibold))
                        .foregroundStyle(AppTheme.primaryText(for: colorScheme))
                        .lineLimit(1)
                        .multilineTextAlignment(.leading)

                    Spacer(minLength: 4)

                    if article.accumulatedReadingTime > 0 {
                        Label {
                            Text(AppTheme.formatReadingTime(article.accumulatedReadingTime))
                        } icon: {
                            Image(systemName: "clock")
                        }
                        .font(.caption.weight(.medium))
                        .foregroundStyle(AppTheme.secondaryText(for: colorScheme))
                        .fixedSize(horizontal: true, vertical: false)
                    }
                }

                Text("[\(article.domain)]")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(Color.accentColor)
            }

            if !article.description.isEmpty {
                Text(article.description)
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryText(for: colorScheme))
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background {
            RoundedRectangle(cornerRadius: 14)
                .fill(colorScheme == .dark ? Color(hex: 0x2A2723).opacity(0.4) : Color.white.opacity(0.65))
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))
        }
        .overlay {
            RoundedRectangle(cornerRadius: 14)
                .strokeBorder(colorScheme == .dark ? Color.white.opacity(0.15) : Color.white.opacity(0.85), lineWidth: 1)
        }
        .shadow(color: colorScheme == .dark ? Color.black.opacity(0.3) : Color(hex: 0x3D2B1F).opacity(0.08), radius: 8, x: 0, y: 4)
        .contentShape(RoundedRectangle(cornerRadius: 14))
    }
}
