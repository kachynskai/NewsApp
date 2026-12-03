//
//  ArticleFromDTO.swift
//  NewsApp
//
//  Created by Iryna on 02.12.2026.
//

import Foundation

extension Article {
    
    // Returns nil for articles that cannot be shown or saved:
    // no valid URL, no title, an unparsable date, or a "[Removed]" placeholder.
    init?(dto: ArticleDTO) {
        guard let url = dto.url.flatMap({URL(string: $0)}),
              //SFSafariViewController accepts only http or https URL
              ["http", "https"].contains(url.scheme?.lowercased()),
              let rawTitle = Self.cleaned(dto.title),
              rawTitle != Self.removedPlaceholder,
              let publishedAt = dto.publishedAt.flatMap({Self.parseDate($0)})
        else {return nil}
        
        let sourceName = Self.cleaned(dto.source?.name) ?? url.host() ?? ""
        
        self.init(url: url, title: Self.removingSourceSuffix(from: rawTitle, sourceName: sourceName),
                  summary: Self.cleaned(dto.description),
                  author: Self.cleaned(dto.author), sourceName: sourceName,
                  imageURL: dto.urlToImage.flatMap {URL(string: $0)}, publishedAt: publishedAt
        )
        
    }
}

private extension Article {
    
    // NewsAPI keeps deleted articles in results under this title
    static let removedPlaceholder = "[Removed]"
    
    // NewsAPI dates usually don't have fractional seconds, but some sources include them
    static let isoFormat = Date.ISO8601FormatStyle()
    static let isoFormatWithFractionalSeconds = Date.ISO8601FormatStyle(includingFractionalSeconds: true)
    
    static func parseDate(_ string: String) -> Date? {
        (try? isoFormat.parse(string)) ?? (try? isoFormatWithFractionalSeconds.parse(string))
    }
    
    static func cleaned(_ value: String?) -> String? {
        guard let trimmed = value?.trimmingCharacters(in: .whitespacesAndNewlines), !trimmed.isEmpty
                else { return nil }
        return trimmed
    }
    
    static func removingSourceSuffix(from title: String, sourceName: String) -> String {
        let suffix = " - \(sourceName)"
        guard title.hasSuffix(suffix), title.count > suffix.count else { return title }
        return String(title.dropLast(suffix.count))
    }
}
