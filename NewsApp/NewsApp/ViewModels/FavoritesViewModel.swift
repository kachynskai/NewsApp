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
    // tells "not loaded yet" apart from "loaded and empty" for the empty state
    private(set) var hasLoaded = false
    var errorMessage: String?

    private var hasMorePages = false
    // separate from NewsEndpoint.pageSize: this one is about the local database
    private static let pageSize = 10

    private let favoritesStore: FavoritesStore

    init(favoritesStore: FavoritesStore) {
        self.favoritesStore = favoritesStore
    }

    // re-reads the database, keeping as many rows as are already shown,
    // so coming back to the tab doesn't collapse a scrolled list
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

    // swipe to delete hands over row positions, turn them into articles first,
    // because removing one shifts the positions of the rest
    func remove(atOffsets offsets: IndexSet) {
        let articlesToRemove = offsets.map { articles[$0] }
        articlesToRemove.forEach { remove($0) }
    }

    private func load(offset: Int, limit: Int, replacing: Bool) {
        do {
            let page = try favoritesStore.fetchPage(offset: offset, limit: limit)
            articles = replacing ? page : articles + page
            // a full page means there may be more, a short one means the end
            hasMorePages = page.count == limit
        } catch {
            errorMessage = "Couldn't load favorites. Please try again."
        }
        hasLoaded = true
    }
}
