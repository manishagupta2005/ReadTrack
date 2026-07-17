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
        VStack(alignment: .leading, spacing: 14) {
            sectionHeader("SELECT ARTICLE TO INSPECT")

            if store.articles.isEmpty {
                Text("No articles available")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryText(for: colorScheme))
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(store.articles.enumerated()), id: \.element.id) { index, article in
                        if index > 0 {
                            Divider()
                                .padding(.vertical, 10)
                        }
                        Button {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                selectedArticleID = article.id
                            }
                        } label: {
                            HStack {
                                Text(AppTheme.cleanConciseTitle(article.title))
                                    .font(.subheadline.weight(selectedArticleID == article.id ? .semibold : .regular))
                                    .foregroundStyle(AppTheme.primaryText(for: colorScheme))
                                    .lineLimit(1)
                                Spacer()
                                if selectedArticleID == article.id {
                                    Text("Selected")
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(Color.accentColor)
                                }
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .appCardStyle(colorScheme: colorScheme, cornerRadius: 14)
    }

    private func comparisonCard(for article: Article) -> some View {
        let memTime = article.accumulatedReadingTime
        let diskTime = store.rawDiskTime(for: article.id)
        let delta = abs(memTime - diskTime)
        let isSynced = delta < 0.001

        return VStack(alignment: .leading, spacing: 14) {
            HStack {
                sectionHeader("MEMORY vs DISK STATE")
                Spacer()
                Text(isSynced ? "Synced" : String(format: "Diff: %.1fs", delta))
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(isSynced ? .green : .orange)
            }

            HStack(alignment: .top, spacing: 16) {
                valueColumn(
                    label: "Memory (RAM)",
                    value: memTime,
                    color: .blue
                )

                Divider()
                    .frame(height: 50)

                valueColumn(
                    label: "Disk (Storage)",
                    value: diskTime,
                    color: .orange
                )
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .appCardStyle(colorScheme: colorScheme, cornerRadius: 14)
    }

    private func valueColumn(
        label: String, value: TimeInterval, color: Color
    ) -> some View {
        VStack(alignment: .leading, spacing: 4) {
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
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func simulationSection(for article: Article) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionHeader("SIMULATE DISAGREEMENT & TEST MERGE")

            VStack(spacing: 0) {
                simulationActionRow(
                    title: "+30s Memory",
                    subtitle: "Add 30 seconds to unsaved RAM session",
                    color: .blue
                ) {
                    withAnimation {
                        if let idx = store.articles.firstIndex(where: { $0.id == article.id }) {
                            store.articles[idx].accumulatedReadingTime += 30
                        }
                    }
                }

                Divider()
                    .padding(.vertical, 10)

                simulationActionRow(
                    title: "Reset Memory",
                    subtitle: "Simulate app crash by zeroing RAM time",
                    color: .orange
                ) {
                    withAnimation {
                        store.resetMemoryTime(for: article.id)
                    }
                }

                Divider()
                    .padding(.vertical, 10)

                simulationActionRow(
                    title: "Corrupt Disk",
                    subtitle: "Set disk storage to negative time (-10s)",
                    color: .red
                ) {
                    withAnimation {
                        store.corruptDiskTime(for: article.id)
                    }
                }

                Divider()
                    .padding(.vertical, 10)

                simulationActionRow(
                    title: "Run Merge Now",
                    subtitle: "Apply reconciliation rule and log audit trail",
                    color: .green
                ) {
                    withAnimation {
                        store.forceMerge(for: article.id)
                    }
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .appCardStyle(colorScheme: colorScheme, cornerRadius: 14)
    }

    private func simulationActionRow(
        title: String, subtitle: String, color: Color, action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(color)
                    Text(subtitle)
                        .font(.caption2)
                        .foregroundStyle(AppTheme.secondaryText(for: colorScheme))
                }
                Spacer()
                Text("Run")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(color)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(color.opacity(0.12), in: Capsule())
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var mergeLogSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                sectionHeader("MERGE AUDIT TRAIL")
                Spacer()
                Text("\(store.mergeLogs.count) events")
                    .font(.caption2)
                    .foregroundStyle(AppTheme.secondaryText(for: colorScheme))
            }

            if store.mergeLogs.isEmpty {
                Text("No merge events yet.")
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText(for: colorScheme))
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(store.mergeLogs.suffix(20).reversed().enumerated()), id: \.element.id) { index, log in
                        if index > 0 {
                            Divider()
                                .padding(.vertical, 10)
                        }
                        mergeLogRow(log)
                    }
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .appCardStyle(colorScheme: colorScheme, cornerRadius: 14)
    }

    private func mergeLogRow(_ log: MergeLog) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(log.rule.rawValue)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(ruleColor(log.rule))
                Spacer()
                Text(log.timestamp, style: .time)
                    .font(.caption2)
                    .foregroundStyle(AppTheme.secondaryText(for: colorScheme))
            }

            HStack(spacing: 14) {
                Text(String(format: "RAM: %.1fs", log.memoryValue))
                Text(String(format: "Disk: %.1fs", log.diskValue))
                Text(String(format: "Resolved: %.1fs", log.resolvedValue))
            }
            .font(.system(.caption, design: .monospaced))
            .foregroundStyle(AppTheme.secondaryText(for: colorScheme))

            Text(AppTheme.cleanConciseTitle(log.articleTitle))
                .font(.caption2)
                .foregroundStyle(AppTheme.secondaryText(for: colorScheme).opacity(0.7))
                .lineLimit(1)
        }
    }

    private var rulesLegend: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionHeader("MERGE RULES & PREVENTING DISCREPANCIES")

            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(MergeRule.allCases.enumerated()), id: \.element) { index, rule in
                    if index > 0 {
                        Divider()
                            .padding(.vertical, 10)
                    }
                    HStack(alignment: .top, spacing: 10) {
                        Circle()
                            .fill(ruleColor(rule))
                            .frame(width: 8, height: 8)
                            .padding(.top, 5)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(rule.rawValue)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(AppTheme.primaryText(for: colorScheme))
                            Text(rule.explanation)
                                .font(.caption2)
                                .foregroundStyle(AppTheme.secondaryText(for: colorScheme))
                        }
                    }
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .appCardStyle(colorScheme: colorScheme, cornerRadius: 14)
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
