//
//  DebugPanelView.swift
//  ReadTrack
//
//  Created by Manisha on 16/07/26.
//

import SwiftUI

struct DebugPanelView: View {

    var store: ArticleStore

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss

    @State private var selectedArticleID: UUID?

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.backgroundGradient(for: colorScheme)
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        articleSelector
                        if let id = selectedArticleID,
                           let article = store.articles.first(where: { $0.id == id }) {
                            comparisonCard(for: article)
                            simulationSection(for: article)
                        }
                        mergeLogSection
                        rulesLegend
                    }
                    .padding()
                }
            }
            .navigationTitle("Debug Panel")
            .navigationBarTitleDisplayMode(.inline)
            .presentationDragIndicator(.visible)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title3)
                            .symbolRenderingMode(.hierarchical)
                            .foregroundStyle(AppTheme.secondaryText(for: colorScheme))
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button { dismiss() } label: {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.title3)
                            .symbolRenderingMode(.hierarchical)
                            .foregroundStyle(Color.accentColor)
                    }
                }
            }
            .onAppear {
                if selectedArticleID == nil {
                    selectedArticleID = store.articles.first?.id
                }
            }
        }
    }

    private var articleSelector: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionHeader("SELECT ARTICLE TO INSPECT")

            if store.articles.isEmpty {
                Text("No articles available")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryText(for: colorScheme))
                    .padding(14)
                    .frame(maxWidth: .infinity)
                    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12))
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(store.articles) { article in
                            Button {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    selectedArticleID = article.id
                                }
                            } label: {
                                HStack(spacing: 8) {
                                    Text(AppTheme.cleanConciseTitle(article.title))
                                        .font(.subheadline.weight(selectedArticleID == article.id ? .bold : .regular))
                                        .foregroundStyle(AppTheme.primaryText(for: colorScheme))
                                        .lineLimit(1)
                                    if selectedArticleID == article.id {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundStyle(Color.accentColor)
                                    }
                                }
                                .padding(.horizontal, 14)
                                .padding(.vertical, 10)
                                .background(
                                    selectedArticleID == article.id ? Color.accentColor.opacity(0.15) : Color.clear,
                                    in: RoundedRectangle(cornerRadius: 10)
                                )
                                .background(
                                    .thinMaterial,
                                    in: RoundedRectangle(cornerRadius: 10)
                                )
                                .overlay {
                                    if selectedArticleID == article.id {
                                        RoundedRectangle(cornerRadius: 10)
                                            .strokeBorder(Color.accentColor.opacity(0.6), lineWidth: 1.5)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    private func comparisonCard(for article: Article) -> some View {
        let memTime = article.accumulatedReadingTime
        let diskTime = store.rawDiskTime(for: article.id)
        let delta = abs(memTime - diskTime)
        let isSynced = delta < 0.001

        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                sectionHeader("MEMORY vs DISK STATE")
                Spacer()
                HStack(spacing: 4) {
                    Image(systemName: isSynced ? "checkmark.seal.fill" : "exclamationmark.triangle.fill")
                    Text(isSynced ? "Synced" : String(format: "Disagree (Δ %.1fs)", delta))
                }
                .font(.caption.weight(.bold))
                .foregroundStyle(isSynced ? .green : .orange)
            }

            HStack(spacing: 12) {
                valueCard(
                    label: "Memory (RAM)",
                    value: memTime,
                    icon: "memorychip",
                    color: .blue
                )
                valueCard(
                    label: "Disk (Storage)",
                    value: diskTime,
                    icon: "internaldrive",
                    color: .orange
                )
            }
        }
    }

    private func valueCard(
        label: String, value: TimeInterval, icon: String, color: Color
    ) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)
            Text(label)
                .font(.caption.weight(.medium))
                .foregroundStyle(AppTheme.secondaryText(for: colorScheme))
            Text(String(format: "%.2fs", value))
                .font(.system(.title3, design: .monospaced, weight: .bold))
                .foregroundStyle(AppTheme.primaryText(for: colorScheme))
            Text(AppTheme.formatReadingTime(value))
                .font(.caption2)
                .foregroundStyle(AppTheme.secondaryText(for: colorScheme))
        }
        .frame(maxWidth: .infinity)
        .padding(16)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))
    }

    private func simulationSection(for article: Article) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionHeader("SIMULATE DISAGREEMENT & TEST MERGE")

            Text("Use these controls to demonstrate how the merge engine resolves discrepancies without double counting or jumping backward.")
                .font(.caption2)
                .foregroundStyle(AppTheme.secondaryText(for: colorScheme))

            VStack(spacing: 10) {
                HStack(spacing: 10) {
                    Button {
                        withAnimation {
                            if let idx = store.articles.firstIndex(where: { $0.id == article.id }) {
                                store.articles[idx].accumulatedReadingTime += 30
                            }
                        }
                    } label: {
                        simulationButtonLabel(
                            title: "+30s Memory",
                            subtitle: "Unsaved Session",
                            icon: "plus.circle.fill",
                            color: .blue
                        )
                    }

                    Button {
                        withAnimation {
                            store.resetMemoryTime(for: article.id)
                        }
                    } label: {
                        simulationButtonLabel(
                            title: "Reset Memory",
                            subtitle: "Simulate Crash",
                            icon: "arrow.counterclockwise.circle.fill",
                            color: .orange
                        )
                    }
                }

                HStack(spacing: 10) {
                    Button {
                        withAnimation {
                            store.corruptDiskTime(for: article.id)
                        }
                    } label: {
                        simulationButtonLabel(
                            title: "Corrupt Disk",
                            subtitle: "Set to -10s",
                            icon: "xmark.octagon.fill",
                            color: .red
                        )
                    }

                    Button {
                        withAnimation {
                            store.forceMerge(for: article.id)
                        }
                    } label: {
                        simulationButtonLabel(
                            title: "Run Merge Now",
                            subtitle: "Apply Rule & Log",
                            icon: "bolt.fill",
                            color: .green
                        )
                    }
                }
            }
        }
        .padding(14)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))
    }

    private func simulationButtonLabel(
        title: String, subtitle: String, icon: String, color: Color
    ) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(color)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(AppTheme.primaryText(for: colorScheme))
                Text(subtitle)
                    .font(.caption2)
                    .foregroundStyle(AppTheme.secondaryText(for: colorScheme))
            }
            Spacer()
        }
        .padding(10)
        .frame(maxWidth: .infinity)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 10))
    }

    private var mergeLogSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                sectionHeader("MERGE AUDIT TRAIL")
                Spacer()
                Text("\(store.mergeLogs.count) events")
                    .font(.caption2)
                    .foregroundStyle(AppTheme.secondaryText(for: colorScheme))
            }

            if store.mergeLogs.isEmpty {
                Text("No merge events yet. Tap 'Run Merge Now' or start reading to generate logs.")
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText(for: colorScheme))
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12))
            } else {
                ForEach(store.mergeLogs.suffix(20).reversed()) { log in
                    mergeLogRow(log)
                }
            }
        }
    }

    private func mergeLogRow(_ log: MergeLog) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(log.rule.emoji)
                Text(log.rule.rawValue)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(ruleColor(log.rule))
                Spacer()
                Text(log.timestamp, style: .time)
                    .font(.caption2)
                    .foregroundStyle(AppTheme.secondaryText(for: colorScheme))
            }

            HStack(spacing: 16) {
                Label(String(format: "RAM: %.1fs", log.memoryValue), systemImage: "memorychip")
                Label(String(format: "Disk: %.1fs", log.diskValue), systemImage: "internaldrive")
                Label(String(format: "→ Resolved: %.1fs", log.resolvedValue), systemImage: "checkmark.circle")
            }
            .font(.system(.caption2, design: .monospaced))
            .foregroundStyle(AppTheme.secondaryText(for: colorScheme))

            Text(AppTheme.cleanConciseTitle(log.articleTitle))
                .font(.caption2)
                .foregroundStyle(AppTheme.secondaryText(for: colorScheme).opacity(0.7))
                .lineLimit(1)
        }
        .padding(12)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 10))
    }

    private var rulesLegend: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionHeader("MERGE RULES & PREVENTING DISCREPANCIES")

            VStack(alignment: .leading, spacing: 10) {
                ForEach(MergeRule.allCases, id: \.self) { rule in
                    HStack(alignment: .top, spacing: 8) {
                        Text(rule.emoji)
                            .frame(width: 24)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(rule.rawValue)
                                .font(.caption.weight(.bold))
                                .foregroundStyle(ruleColor(rule))
                            Text(rule.explanation)
                                .font(.caption2)
                                .foregroundStyle(AppTheme.secondaryText(for: colorScheme))
                        }
                    }
                }
            }
            .padding(14)
            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12))
        }
    }

    private func sectionHeader(_ text: String) -> some View {
        Text(text)
            .font(.caption.weight(.bold))
            .foregroundStyle(AppTheme.secondaryText(for: colorScheme))
    }

    private func ruleColor(_ rule: MergeRule) -> Color {
        switch rule {
        case .equal:          .green
        case .memoryAhead:    .blue
        case .diskAhead:      .orange
        case .clampedNegative: .red
        }
    }
}
