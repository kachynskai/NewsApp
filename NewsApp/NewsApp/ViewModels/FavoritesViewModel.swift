//
//  FavoritesViewModel.swift
//  NewsApp
//
//  Created by Iryna on 02.12.2026.
//

import Foundation

@MainActor
@Observable
final class FavoritesViewModel {
    private(set) var articles: [Article] = []
    // Distinguishes "not loaded yet" from "loaded and empty" for the empty state.
    private(set) var hasLoaded = false
    var errorMessage: String?

    private var hasMorePages = false
    private static let pageSize = 10

    private let favoritesStore: FavoritesStore

    init(favoritesStore: FavoritesStore) {
        self.favoritesStore = favoritesStore
    }

    // Re-reads from the database. Keeps as many rows as are already shown,
    // so returning to the tab doesn't collapse a list the user has scrolled.
    func reload() {
        load(offset: 0, limit: max(Self.pageSize, articles.count), replacing: true)
    }

    func loadMoreIfNeeded(currentArticle: Article) {
        guard currentArticle.id == articles.last?.id, hasMorePages else { return }
        load(offset: articles.count, limit: Self.pageSize, replacing: false)
    }

    func remove(_ article: Article) {
        do {
            try favoritesStore.remove(article)
            articles.removeAll { $0.id == article.id }
        } catch {
            errorMessage = "Couldn't remove the article. Please try again."
        }
    }

    // Swipe-to-delete hands over row positions; resolve them to articles first,
    // because removing one shifts the positions of the rest.
    func remove(atOffsets offsets: IndexSet) {
        let articlesToRemove = offsets.map { articles[$0] }
        articlesToRemove.forEach { remove($0) }
    }

    private func load(offset: Int, limit: Int, replacing: Bool) {
        do {
            let page = try favoritesStore.fetchPage(offset: offset, limit: limit)
            articles = replacing ? page : articles + page
            // A full page means more rows may follow; a short one means the end.
            hasMorePages = page.count == limit
        } catch {
            errorMessage = "Couldn't load favorites. Please try again."
        }
        hasLoaded = true
    }
}
