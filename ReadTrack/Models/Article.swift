//
//  Article.swift
//  ReadTrack
//
//  Created by Manisha on 16/07/26.
//

import Foundation

struct Article: Identifiable, Codable, Equatable {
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

    var domain: String {
        url.host() ?? url.absoluteString
    }
}
