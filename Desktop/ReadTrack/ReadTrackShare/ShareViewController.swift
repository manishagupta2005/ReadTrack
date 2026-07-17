//
//  ShareViewController.swift
//  ReadTrackShare
//
//  Created by Manisha on 16/07/26.
//

import UIKit
import UniformTypeIdentifiers
import LinkPresentation

class ShareViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear
        handleSharedContent()
    }

    private func handleSharedContent() {
        guard let extensionItem = extensionContext?.inputItems.first as? NSExtensionItem,
              let attachments = extensionItem.attachments else {
            finish()
            return
        }

        if let provider = attachments.first(where: {
            $0.hasItemConformingToTypeIdentifier(UTType.url.identifier)
        }) {
            provider.loadItem(forTypeIdentifier: UTType.url.identifier) { [weak self] item, _ in
                if let url = item as? URL {
                    self?.saveArticle(url: url)
                } else {
                    self?.finish()
                }
            }
        } else if let provider = attachments.first(where: {
            $0.hasItemConformingToTypeIdentifier(UTType.plainText.identifier)
        }) {
            provider.loadItem(forTypeIdentifier: UTType.plainText.identifier) { [weak self] item, _ in
                if let text = item as? String,
                   let url = URL(string: text),
                   url.scheme == "http" || url.scheme == "https" {
                    self?.saveArticle(url: url)
                } else {
                    self?.finish()
                }
            }
        } else {
            finish()
        }
    }

    private func saveArticle(url: URL) {
        Task {
            let details = await Self.fetchDetails(for: url)
            appendToDisk(url: url, title: details.title, description: details.description)
        }
    }

    private func appendToDisk(url: URL, title: String, description: String) {
        let fileURL = Self.sharedFileURL()
        var articles = Self.loadArticles(from: fileURL)

        guard !articles.contains(where: { $0.url == url }) else {
            finish()
            return
        }

        let newArticle = ShareArticle(
            id: UUID(),
            url: url,
            title: title,
            description: description,
            dateAdded: Date(),
            accumulatedReadingTime: 0,
            scrollPosition: 0,
            isPinned: false
        )
        articles.append(newArticle)

        if let data = try? JSONEncoder().encode(articles) {
            try? data.write(to: fileURL, options: .atomic)
        }

        finish()
    }

    private func finish() {
        DispatchQueue.main.async {
            self.extensionContext?.completeRequest(returningItems: nil)
        }
    }

    private static let appGroupID = "group.in.galgotias.ReadTrack"

    private static func sharedFileURL() -> URL {
        let container = FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: appGroupID
        )!
        return container.appendingPathComponent("articles.json")
    }

    private static func loadArticles(from url: URL) -> [ShareArticle] {
        guard let data = try? Data(contentsOf: url) else { return [] }
        return (try? JSONDecoder().decode([ShareArticle].self, from: data)) ?? []
    }

    private static func fetchDetails(for url: URL) async -> (title: String, description: String) {
        async let lpTitle = fetchTitleViaLPMetadata(for: url)
        async let htmlData = fetchHTMLContent(for: url)

        let titleFromLP = await lpTitle
        let (titleFromHTML, descFromHTML) = await htmlData

        let resolvedTitle: String
        if let t = titleFromLP, !t.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            resolvedTitle = t.trimmingCharacters(in: .whitespacesAndNewlines)
        } else if let t = titleFromHTML, !t.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            resolvedTitle = t.trimmingCharacters(in: .whitespacesAndNewlines)
        } else {
            resolvedTitle = url.host() ?? "Untitled Article"
        }

        let resolvedDesc = descFromHTML?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return (cleanConciseTitle(resolvedTitle), resolvedDesc)
    }

    private static func fetchTitleViaLPMetadata(for url: URL) async -> String? {
        await withCheckedContinuation { continuation in
            let provider = LPMetadataProvider()
            provider.startFetchingMetadata(for: url) { metadata, _ in
                continuation.resume(returning: metadata?.title)
            }
        }
    }

    private static func fetchHTMLContent(for url: URL) async -> (title: String?, description: String?) {
        var request = URLRequest(url: url)
        request.timeoutInterval = 8.0
        request.setValue("Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1", forHTTPHeaderField: "User-Agent")

        guard let (data, response) = try? await URLSession.shared.data(for: request),
              let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode),
              let html = String(data: data, encoding: .utf8) ?? String(data: data, encoding: .isoLatin1) else {
            return (nil, nil)
        }

        let title = extractRegex(pattern: "(?i)<title[^>]*>(.*?)</title>", from: html)
            .map { cleanHTML($0) }

        var desc = extractRegex(pattern: "(?i)<meta[^>]+property=[\"']og:description[\"'][^>]+content=[\"']([^\"']+)[\"']", from: html)
            ?? extractRegex(pattern: "(?i)<meta[^>]+content=[\"']([^\"']+)[\"'][^>]+property=[\"']og:description[\"']", from: html)
            ?? extractRegex(pattern: "(?i)<meta[^>]+name=[\"']description[\"'][^>]+content=[\"']([^\"']+)[\"']", from: html)
            ?? extractRegex(pattern: "(?i)<meta[^>]+content=[\"']([^\"']+)[\"'][^>]+name=[\"']description[\"']", from: html)

        desc = desc.map { cleanHTML($0) }

        if desc == nil || (desc?.count ?? 0) < 30 {
            let paragraphs = extractAllParagraphs(from: html)
            if !paragraphs.isEmpty {
                let combined = paragraphs.prefix(3).joined(separator: " ")
                let cleaned = cleanHTML(combined)
                if !cleaned.isEmpty {
                    if let existing = desc, !existing.isEmpty {
                        desc = "\(existing) — \(cleaned)"
                    } else {
                        desc = cleaned
                    }
                }
            }
        }

        if let d = desc, d.count > 220 {
            let truncated = String(d.prefix(217)).trimmingCharacters(in: .whitespacesAndNewlines) + "..."
            desc = truncated
        }

        return (title, desc)
    }

    private static func extractRegex(pattern: String, from text: String) -> String? {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.dotMatchesLineSeparators]) else { return nil }
        let nsString = text as NSString
        let results = regex.matches(in: text, options: [], range: NSRange(location: 0, length: nsString.length))
        for match in results where match.numberOfRanges > 1 {
            let range = match.range(at: 1)
            if range.location != NSNotFound {
                return nsString.substring(with: range)
            }
        }
        return nil
    }

    private static func extractAllParagraphs(from html: String) -> [String] {
        guard let regex = try? NSRegularExpression(pattern: "(?i)<p[^>]*>(.*?)</p>", options: [.dotMatchesLineSeparators]) else { return [] }
        let nsString = html as NSString
        let results = regex.matches(in: html, options: [], range: NSRange(location: 0, length: nsString.length))
        var paragraphs: [String] = []
        for match in results where match.numberOfRanges > 1 {
            let range = match.range(at: 1)
            if range.location != NSNotFound {
                let raw = nsString.substring(with: range)
                let cleaned = cleanHTML(raw)
                if cleaned.count > 25 && !cleaned.lowercased().contains("cookie") && !cleaned.lowercased().contains("javascript") && !cleaned.lowercased().contains("subscribe") {
                    paragraphs.append(cleaned)
                }
            }
        }
        return paragraphs
    }

    private static func cleanConciseTitle(_ raw: String) -> String {
        var text = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        let separators = [" — ", " – ", " | ", " - ", " : "]
        for sep in separators {
            if let range = text.range(of: sep, options: .backwards) {
                let suffix = text[range.upperBound...]
                if suffix.count < 40 {
                    text = String(text[..<range.lowerBound]).trimmingCharacters(in: .whitespacesAndNewlines)
                }
            }
        }
        if text.count > 46 {
            let truncated = String(text.prefix(44))
            if let lastSpace = truncated.range(of: " ", options: .backwards) {
                text = String(truncated[..<lastSpace.lowerBound]) + "..."
            } else {
                text = truncated + "..."
            }
        }
        return text.isEmpty ? "Untitled Article" : text
    }

    private static func cleanHTML(_ raw: String) -> String {
        var text = raw.replacingOccurrences(of: "<[^>]+>", with: " ", options: .regularExpression)
        let replacements: [String: String] = [
            "&amp;": "&", "&quot;": "\"", "&#039;": "'", "&apos;": "'",
            "&lt;": "<", "&gt;": ">", "&nbsp;": " ", "&#8211;": "–",
            "&#8212;": "—", "&#8216;": "‘", "&#8217;": "’", "&#8220;": "“",
            "&#8221;": "”", "&mdash;": "—", "&ndash;": "–"
        ]
        for (entity, char) in replacements {
            text = text.replacingOccurrences(of: entity, with: char)
        }
        let components = text.components(separatedBy: .whitespacesAndNewlines).filter { !$0.isEmpty }
        return components.joined(separator: " ")
    }
}

struct ShareArticle: Codable {
    let id: UUID
    let url: URL
    var title: String
    var description: String
    let dateAdded: Date
    var accumulatedReadingTime: TimeInterval
    var scrollPosition: Double
    var lastReadElementIndex: Int
    var isPinned: Bool

    enum CodingKeys: String, CodingKey {
        case id, url, title, description, dateAdded, accumulatedReadingTime, scrollPosition, lastReadElementIndex, isPinned
    }

    init(
        id: UUID = UUID(),
        url: URL,
        title: String,
        description: String = "",
        dateAdded: Date = Date(),
        accumulatedReadingTime: TimeInterval = 0,
        scrollPosition: Double = 0,
        lastReadElementIndex: Int = -1,
        isPinned: Bool = false
    ) {
        self.id = id
        self.url = url
        self.title = title
        self.description = description
        self.dateAdded = dateAdded
        self.accumulatedReadingTime = accumulatedReadingTime
        self.scrollPosition = scrollPosition
        self.lastReadElementIndex = lastReadElementIndex
        self.isPinned = isPinned
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        url = try container.decode(URL.self, forKey: .url)
        title = try container.decodeIfPresent(String.self, forKey: .title) ?? "Untitled"
        description = try container.decodeIfPresent(String.self, forKey: .description) ?? ""
        dateAdded = try container.decodeIfPresent(Date.self, forKey: .dateAdded) ?? Date()
        accumulatedReadingTime = try container.decodeIfPresent(TimeInterval.self, forKey: .accumulatedReadingTime) ?? 0
        scrollPosition = try container.decodeIfPresent(Double.self, forKey: .scrollPosition) ?? 0
        lastReadElementIndex = try container.decodeIfPresent(Int.self, forKey: .lastReadElementIndex) ?? -1
        isPinned = try container.decodeIfPresent(Bool.self, forKey: .isPinned) ?? false
    }
}
