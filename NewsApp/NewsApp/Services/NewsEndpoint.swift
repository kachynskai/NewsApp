//
//  NewsEndpoint.swift
//  NewsApp
//
//  Created by Iryna on 01.12.2026.
//

import Foundation

// every request the app makes, url building lives in one place
enum NewsEndpoint {
    case topHeadlines(category: NewsCategory?, page: Int)
    case search(query: String, page: Int)
    
    static let pageSize = 10
    
    // two endpoints: /everything searches the whole archive,
    // top-headlines would only match a handful of current headlines
    private var path: String {
        switch self {
        case .topHeadlines: "/v2/top-headlines"
        case .search: "/v2/everything"
        }
    }
    
    private var queryItems: [URLQueryItem] {
        switch self {
        case let .topHeadlines(category, page):
            // top-headlines needs a country, category or source, "us" is what the docs list
            var items = [URLQueryItem(name: "country", value: "us")]
            if let category {
                items.append(URLQueryItem(name: "category", value: category.rawValue))
            }
            return items + Self.paginationItems(page: page)
            
        case let .search(query, page):
            return [
                URLQueryItem(name: "q", value: query),
                URLQueryItem(name: "sortBy", value: "publishedAt")
            ] + Self.paginationItems(page: page)
        }
    }
    
    private static func paginationItems(page: Int) -> [URLQueryItem] {
        [
            URLQueryItem(name: "page", value: String(page)),
            URLQueryItem(name: "pageSize", value: String(pageSize))
        ]
    }
    
    func makeRequest(apiKey: String) throws -> URLRequest {
        
        var components = URLComponents()
        components.scheme = "https"
        components.host = "newsapi.org"
        components.path = path
        components.queryItems = queryItems
        
        guard let url = components.url else { throw NetworkError.invalidURL }
        
        var request = URLRequest(url: url)
        // header instead of a query param keeps the key out of urls and logs
        request.setValue(apiKey, forHTTPHeaderField: "X-Api-Key")
        
        return request
    }
}
