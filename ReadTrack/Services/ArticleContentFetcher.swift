//
//  ArticleContentFetcher.swift
//  ReadTrack
//
//  Created by Manisha on 16/07/26.
//

import Foundation
import LinkPresentation

struct ArticleContentFetcher {

    static func fetchDetails(for url: URL) async -> (title: String, description: String) {
        async let lpTitle = fetchTitleViaLPMetadata(for: url)
        async let htmlData = fetchHTMLContent(for: url)

        let titleFromLP = await lpTitle
        let (titleFromHTML, descFromHTML) = await htmlData

        let resolvedTitle: String
        if let t = titleFromLP, !t.trimmed().isEmpty {
            resolvedTitle = t.trimmed()
        } else if let t = titleFromHTML, !t.trimmed().isEmpty {
            resolvedTitle = t.trimmed()
        } else {
            resolvedTitle = url.host() ?? "Untitled Article"
        }

        let resolvedDesc = descFromHTML?.trimmed() ?? ""
        return (AppTheme.cleanConciseTitle(resolvedTitle), resolvedDesc)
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

extension String {
    func trimmed() -> String {
        trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
