//
//  TestDoubles.swift
//  NewsAppTests
//
//  Created by Iryna on 03.12.2026.
//

import Foundation
@testable import NewsApp

// canned pages per page number, records every call so tests can check what was requested
@MainActor
final class MockNewsService: NewsServiceProtocol {
    var headlinesPages: [Int: Result<ArticlesPage, Error>] = [:]
    var searchResult: Result<ArticlesPage, Error> = .success(.empty)

    private(set) var headlinesCalls: [(category: NewsCategory?, page: Int)] = []
    private(set) var searchCalls: [(query: String, page: Int)] = []

    func topHeadlines(category: NewsCategory?, page: Int) async throws -> ArticlesPage {
        headlinesCalls.append((category, page))
        return try (headlinesPages[page] ?? .success(.empty)).get()
    }

    func search(query: String, page: Int) async throws -> ArticlesPage {
        searchCalls.append((query, page))
        return try searchResult.get()
    }
}

// in-memory stand-in for Core Data, newest saves first like the real one
@MainActor
final class MockFavoritesRepository: FavoritesRepositoryProtocol {
    struct Failure: Error {}

    var stored: [Article] = []
    var shouldFail = false

    func fetchPage(offset: Int, limit: Int) throws -> [Article] {
        try failIfNeeded()
        return Array(stored.dropFirst(offset).prefix(limit))
    }

    func fetchSavedURLs() throws -> Set<URL> {
        try failIfNeeded()
        return Set(stored.map(\.url))
    }

    func save(_ article: Article) throws {
        try failIfNeeded()
        stored.removeAll { $0.url == article.url }
        stored.insert(article, at: 0)
    }

    func delete(url: URL) throws {
        try failIfNeeded()
        stored.removeAll { $0.url == url }
    }

    private func failIfNeeded() throws {
        if shouldFail { throw Failure() }
    }
}

// test data helpers, main actor because app types are main-actor isolated by default
@MainActor
extension Article {
    static func stub(_ number: Int) -> Article {
        Article(
            // string literal, can't fail
            url: URL(string: "https://example.com/\(number)")!,
            title: "Article \(number)",
            summary: nil,
            author: nil,
            sourceName: "Example",
            imageURL: nil,
            publishedAt: Date(timeIntervalSince1970: TimeInterval(number))
        )
    }
}

@MainActor
extension ArticlesPage {
    static let empty = ArticlesPage(articles: [], hasMorePages: false)

    static func page(_ numbers: ClosedRange<Int>, hasMorePages: Bool) -> ArticlesPage {
        ArticlesPage(articles: numbers.map(Article.stub), hasMorePages: hasMorePages)
    }
}

// polls instead of a fixed sleep, so tests stay fast and don't flake on a slow machine
@MainActor
func waitUntil(timeout: Duration = .seconds(1), _ condition: () -> Bool) async {
    let deadline = ContinuousClock.now + timeout
    while !condition() && ContinuousClock.now < deadline {
        try? await Task.sleep(for: .milliseconds(10))
    }
}
