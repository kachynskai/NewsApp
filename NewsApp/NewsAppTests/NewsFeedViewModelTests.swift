//
//  NewsFeedViewModelTests.swift
//  NewsAppTests
//
//  Created by Iryna on 03.12.2026.
//

import Foundation
import Testing
@testable import NewsApp

@MainActor
struct NewsFeedViewModelTests {
    private let service = MockNewsService()
    private let repository = MockFavoritesRepository()

    // zero debounce, so search tests don't wait 800 ms
    private func makeViewModel(category: NewsCategory? = nil) -> NewsFeedViewModel {
        NewsFeedViewModel(
            service: service,
            favoritesStore: FavoritesStore(repository: repository),
            category: category,
            searchDebounce: .zero
        )
    }

    // MARK: - first page

    @Test func loadsFirstPage() async {
        service.headlinesPages[1] = .success(.page(1...10, hasMorePages: true))
        let viewModel = makeViewModel()

        await viewModel.loadInitialIfNeeded()

        #expect(viewModel.state == .loaded)
        #expect(viewModel.articles.count == 10)
    }

    @Test func showsEmptyStateWhenNothingCameBack() async {
        let viewModel = makeViewModel()

        await viewModel.loadInitialIfNeeded()

        #expect(viewModel.state == .empty)
    }

    @Test func showsServerMessageWhenFirstPageFails() async {
        service.headlinesPages[1] = .failure(NetworkError.server(statusCode: 401, message: "Invalid key"))
        let viewModel = makeViewModel()

        await viewModel.loadInitialIfNeeded()

        #expect(viewModel.state == .failed("Invalid key"))
    }

    @Test func failedRefreshKeepsArticlesOnScreen() async {
        service.headlinesPages[1] = .success(.page(1...10, hasMorePages: false))
        let viewModel = makeViewModel()
        await viewModel.loadInitialIfNeeded()

        service.headlinesPages[1] = .failure(URLError(.notConnectedToInternet))
        await viewModel.refresh()

        #expect(viewModel.state == .loaded)
        #expect(viewModel.articles.count == 10)
        #expect(viewModel.errorMessage != nil)
    }

    // MARK: - pagination

    @Test func loadsNextPageWhenLastRowAppears() async throws {
        service.headlinesPages[1] = .success(.page(1...10, hasMorePages: true))
        service.headlinesPages[2] = .success(.page(11...15, hasMorePages: false))
        let viewModel = makeViewModel()
        await viewModel.loadInitialIfNeeded()

        viewModel.loadMoreIfNeeded(currentArticle: try #require(viewModel.articles.last))
        await waitUntil { viewModel.articles.count == 15 }

        #expect(viewModel.articles.count == 15)
        #expect(service.headlinesCalls.map { $0.page } == [1, 2])
    }

    @Test func stopsWhenThereAreNoMorePages() async throws {
        service.headlinesPages[1] = .success(.page(1...10, hasMorePages: false))
        let viewModel = makeViewModel()
        await viewModel.loadInitialIfNeeded()

        viewModel.loadMoreIfNeeded(currentArticle: try #require(viewModel.articles.last))
        try await Task.sleep(for: .milliseconds(50))

        #expect(service.headlinesCalls.count == 1)
    }

    @Test func skipsArticlesAlreadyShown() async throws {
        service.headlinesPages[1] = .success(.page(1...10, hasMorePages: true))
        // article 10 shows up again, like when new articles shift the pages
        service.headlinesPages[2] = .success(.page(10...15, hasMorePages: false))
        let viewModel = makeViewModel()
        await viewModel.loadInitialIfNeeded()

        viewModel.loadMoreIfNeeded(currentArticle: try #require(viewModel.articles.last))
        await waitUntil { viewModel.articles.count > 10 }

        #expect(viewModel.articles.count == 15)
    }

    // MARK: - search and filters

    @Test func searchesAfterTyping() async {
        service.searchResult = .success(.page(1...3, hasMorePages: false))
        let viewModel = makeViewModel()

        viewModel.searchText = "apple"
        await waitUntil { viewModel.state == .loaded }

        #expect(service.searchCalls.map { $0.query } == ["apple"])
        #expect(viewModel.activeQuery == "apple")
        #expect(viewModel.articles.count == 3)
    }

    @Test func ignoresQueriesShorterThanThreeLetters() async throws {
        let viewModel = makeViewModel()

        viewModel.searchText = "ap"
        try await Task.sleep(for: .milliseconds(50))

        #expect(service.searchCalls.isEmpty)
    }

    @Test func reloadsWithSelectedCategory() async {
        let viewModel = makeViewModel(category: .business)
        await viewModel.loadInitialIfNeeded()

        await viewModel.selectCategory(.sports)

        #expect(service.headlinesCalls.map { $0.category } == [.business, .sports])
    }

    // MARK: - favorites

    @Test func togglesFavorite() {
        let viewModel = makeViewModel()
        let article = Article.stub(1)

        viewModel.toggleFavorite(article)
        #expect(viewModel.isFavorite(article))

        viewModel.toggleFavorite(article)
        #expect(!viewModel.isFavorite(article))
    }

    @Test func reportsFailedFavoriteSave() {
        repository.shouldFail = true
        let viewModel = makeViewModel()
        let article = Article.stub(1)

        viewModel.toggleFavorite(article)

        #expect(!viewModel.isFavorite(article))
        #expect(viewModel.errorMessage != nil)
    }
}
