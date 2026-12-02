//
//  NewsService.swift
//  NewsApp
//
//  Created by Iryna on 02.12.2026.
//

import Foundation

protocol NewsServiceProtocol {
    func topHeadlines(category: NewsCategory?, page: Int) async throws -> ArticlesPage
    func search(query: String, page: Int) async throws -> ArticlesPage
}

final class NewsService: NewsServiceProtocol {
    
    private static let maxAvailableResults = 100
    
    private let client: NewsAPIClient
    
    init(client: NewsAPIClient) {
        self.client = client
    }
    
    func topHeadlines(category: NewsCategory?, page: Int) async throws -> ArticlesPage {
        try await fetchPage(.topHeadlines(category: category, page: page), page: page)
    }
    
    func search(query: String, page: Int) async throws -> ArticlesPage {
        try await fetchPage(.search(query: query, page: page), page: page)
    }
    
    private func fetchPage(_ endpoint: NewsEndpoint, page: Int) async throws -> ArticlesPage {
        
        let response = try await client.fetch(endpoint)
        let articles = (response.articles ?? []).compactMap { Article(dto: $0) }

        let available = min(response.totalResults ?? 0, Self.maxAvailableResults)
        let hasMorePages = page * NewsEndpoint.pageSize < available
        
        return ArticlesPage(articles: articles, hasMorePages: hasMorePages)
    }
}
