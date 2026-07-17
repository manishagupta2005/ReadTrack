//
//  AddArticleSheet.swift
//  ReadTrack
//
//  Created by Manisha on 16/07/26.
//

import SwiftUI
import LinkPresentation

struct AddArticleSheet: View {

    var store: ArticleStore

    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    @State private var urlString = ""
    @State private var title = ""
    @State private var articleDescription = ""
    @State private var isFetchingMetadata = false
    @State private var showError = false
    @State private var errorMessage = ""

    private var isValidURL: Bool {
        guard let url = URL(string: urlString) else { return false }
        return url.scheme == "http" || url.scheme == "https"
    }

    private var canSave: Bool {
        isValidURL && !title.trimmed().isEmpty && !articleDescription.trimmed().isEmpty
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.backgroundGradient(for: colorScheme)
                    .ignoresSafeArea()

                VStack(spacing: 24) {
                    fieldSection(label: "Article URL") {
                        TextField("https://example.com/article", text: $urlString)
                            .textFieldStyle(.plain)
                            .keyboardType(.URL)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .padding(14)
                            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12))
                            .onChange(of: urlString) {
                                if isValidURL && (title.isEmpty || articleDescription.isEmpty) {
                                    fetchDetails()
                                }
                            }
                    }

                    fieldSection(label: "Title") {
                        HStack {
                            TextField("Article title", text: $title)
                                .textFieldStyle(.plain)
                                .padding(14)

                            if isFetchingMetadata {
                                ProgressView()
                                    .padding(.trailing, 14)
                            }
                        }
                        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12))
                    }

                    fieldSection(label: "Description") {
                        ZStack(alignment: .topTrailing) {
                            TextField("What is this article about?", text: $articleDescription, axis: .vertical)
                                .textFieldStyle(.plain)
                                .lineLimit(3...5)
                                .padding(14)
                                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12))

                            if isFetchingMetadata && articleDescription.isEmpty {
                                ProgressView()
                                    .padding(14)
                            }
                        }
                    }

                    Spacer()
                }
                .padding(20)
            }
            .navigationTitle("Add Article")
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
                    Button { saveArticle() } label: {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.title3)
                            .symbolRenderingMode(.hierarchical)
                            .foregroundStyle(canSave ? Color.accentColor : Color.gray.opacity(0.4))
                    }
                    .disabled(!canSave)
                }
            }
            .alert("Error", isPresented: $showError) {
                Button("OK") { }
            } message: {
                Text(errorMessage)
            }
        }
    }

    private func fieldSection<Content: View>(
        label: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(AppTheme.secondaryText(for: colorScheme))
            content()
        }
    }

    private func fetchDetails() {
        guard let url = URL(string: urlString) else { return }
        isFetchingMetadata = true

        Task {
            let details = await ArticleContentFetcher.fetchDetails(for: url)
            await MainActor.run {
                isFetchingMetadata = false
                if title.trimmed().isEmpty && !details.title.isEmpty {
                    title = details.title
                }
                if articleDescription.trimmed().isEmpty && !details.description.isEmpty {
                    articleDescription = details.description
                }
            }
        }
    }

    private func saveArticle() {
        guard let url = URL(string: urlString) else {
            errorMessage = "Please enter a valid URL."
            showError = true
            return
        }
        guard !title.trimmed().isEmpty && !articleDescription.trimmed().isEmpty else {
            errorMessage = "Title and Description are required."
            showError = true
            return
        }
        store.addArticle(Article(url: url, title: title.trimmed(), description: articleDescription.trimmed()))
        dismiss()
    }
}
