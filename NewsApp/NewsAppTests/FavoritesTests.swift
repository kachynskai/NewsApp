//
//  FavoritesTests.swift
//  NewsAppTests
//
//  Created by Iryna on 03.12.2026.
//

import Foundation
import Testing
@testable import NewsApp

@MainActor
struct FavoritesStoreTests {
    private let repository = MockFavoritesRepository()

    @Test func picksUpAlreadySavedArticlesOnStart() {
        repository.stored = [.stub(1)]

        let store = FavoritesStore(repository: repository)

        #expect(store.isFavorite(.stub(1)))
    }

    @Test func addsAndRemoves() throws {
        let store = FavoritesStore(repository: repository)

        try store.add(.stub(1))
        #expect(store.isFavorite(.stub(1)))
        #expect(repository.stored.count == 1)

        try store.remove(.stub(1))
        #expect(!store.isFavorite(.stub(1)))
        #expect(repository.stored.isEmpty)
    }

    // the UI must never show "saved" for something that didn't make it to the database
    @Test func doesNotMarkArticleWhenSaveFails() {
        let store = FavoritesStore(repository: repository)
        repository.shouldFail = true

        #expect(throws: MockFavoritesRepository.Failure.self) {
            try store.add(.stub(1))
        }
        #expect(!store.isFavorite(.stub(1)))
    }
}

@MainActor
struct FavoritesViewModelTests {
    private let repository = MockFavoritesRepository()

    private func makeViewModel() -> FavoritesViewModel {
        FavoritesViewModel(favoritesStore: FavoritesStore(repository: repository))
    }

    @Test func loadsFavoritesPageByPage() throws {
        repository.stored = (1...15).map(Article.stub)
        let viewModel = makeViewModel()

        viewModel.reload()
        #expect(viewModel.articles.count == 10)

        viewModel.loadMoreIfNeeded(currentArticle: try #require(viewModel.articles.last))
        #expect(viewModel.articles.count == 15)

        // short last page, nothing left to load
        viewModel.loadMoreIfNeeded(currentArticle: try #require(viewModel.articles.last))
        #expect(viewModel.articles.count == 15)
    }

    @Test func removesArticle() {
        repository.stored = [.stub(1), .stub(2)]
        let viewModel = makeViewModel()
        viewModel.reload()

        viewModel.remove(.stub(1))

        #expect(viewModel.articles.map(\.id) == [Article.stub(2).id])
        #expect(repository.stored.count == 1)
    }

    @Test func showsEmptyStateAfterLoadingNothing() {
        let viewModel = makeViewModel()

        viewModel.reload()

        #expect(viewModel.hasLoaded)
        #expect(viewModel.articles.isEmpty)
    }
}
