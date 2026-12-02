//
//  FavoritesStore.swift
//  NewsApp
//
//  Created by Iryna on 02.12.2026.
//

import Foundation

@MainActor
@Observable
final class FavoritesStore{
    
    private(set) var savedURLs: Set<URL> = []
    
    private let repository: FavoritesRepositoryProtocol
    
    init(repository: FavoritesRepositoryProtocol) {
        self.repository = repository
        savedURLs = (try? repository.fetchSavedURLs()) ?? []
    }
    
    func isFavorite(_ article: Article) -> Bool {
        savedURLs.contains(article.url)
    }
    
    func toggle(_ article: Article) throws {
        if isFavorite(article) {
            try remove(article)
        } else {
            try add(article)
        }
    }
    
    func add(_ article: Article) throws {
        try repository.save(article)
        savedURLs.insert(article.url)
    }
    
    func remove(_ article: Article) throws {
        try repository.delete(url: article.url)
        savedURLs.remove(article.url)
    }
    
    func fetchPage(offset: Int, limit: Int) throws -> [Article] {
        try repository.fetchPage(offset: offset, limit: limit)
    }
}
