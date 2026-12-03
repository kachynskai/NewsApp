//
//  ArticleFromDTO.swift
//  NewsApp
//
//  Created by Iryna on 02.12.2026.
//

import Foundation

extension Article {
    
    // nil for articles we can't show or save: no valid url, no title,
    // unparsable date or a "[Removed]" placeholder
    init?(dto: ArticleDTO) {
        guard let url = dto.url.flatMap({ URL(string: $0) }),
              // SFSafariViewController crashes on anything but http(s)
              ["http", "https"].contains(url.scheme?.lowercased()),
              let rawTitle = Self.cleaned(dto.title),
              rawTitle != Self.removedPlaceholder,
              let publishedAt = dto.publishedAt.flatMap({ Self.parseDate($0) })
        else { return nil }
        
        // fall back to the domain, so a missing source name doesn't drop the article
        let sourceName = Self.cleaned(dto.source?.name) ?? url.host() ?? ""
        
        self.init(
            url: url,
            title: Self.removingSourceSuffix(from: rawTitle, sourceName: sourceName),
            summary: Self.cleaned(dto.description),
            author: Self.cleaned(dto.author),
            sourceName: sourceName,
            imageURL: dto.urlToImage.flatMap { URL(string: $0) },
            publishedAt: publishedAt
        )
    }
}

private extension Article {
    
    // NewsAPI keeps deleted articles in the results under this title
    static let removedPlaceholder = "[Removed]"
    
    // dates usually come without fractional seconds, but some sources add them
    static let isoFormat = Date.ISO8601FormatStyle()
    static let isoFormatWithFractionalSeconds = Date.ISO8601FormatStyle(includingFractionalSeconds: true)
    
    static func parseDate(_ string: String) -> Date? {
        (try? isoFormat.parse(string)) ?? (try? isoFormatWithFractionalSeconds.parse(string))
    }
    
    // whitespace-only strings count as missing
    static func cleaned(_ value: String?) -> String? {
        guard let trimmed = value?.trimmingCharacters(in: .whitespacesAndNewlines), !trimmed.isEmpty
        else { return nil }
        return trimmed
    }
    
    // top headlines end with " - <source>", which the row already shows separately
    static func removingSourceSuffix(from title: String, sourceName: String) -> String {
        let suffix = " - \(sourceName)"
        guard title.hasSuffix(suffix), title.count > suffix.count else { return title }
        return String(title.dropLast(suffix.count))
    }
}
