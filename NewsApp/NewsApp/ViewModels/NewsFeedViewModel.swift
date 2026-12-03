//
//  NewsFeedViewModel.swift
//  NewsApp
//
//  Created by Iryna on 02.12.2026.
//

import Foundation

//shared VM by Home and Categories views because both have lists that differ only in which filter is applied

@MainActor
@Observable
final class NewsFeedViewModel {
    
    enum LoadState: Equatable {
        case idle
        case loading
        case loaded
        case empty
        case failed(String)
    }

    private(set) var articles: [Article] = []
    private(set) var state: LoadState = .idle
    private(set) var isLoadingNextPage = false
    private(set) var category: NewsCategory?
    
    private(set) var activeQuery = ""

    var errorMessage: String?

    var searchText = "" {
        didSet { scheduleSearch() }
    }

    private var currentPage = 0
    private var hasMorePages = false
    private var firstPageTask: Task<Void, Never>?
    private var nextPageTask: Task<Void, Never>?
    private var searchTask: Task<Void, Never>?

    private let service: NewsServiceProtocol
    private let favoritesStore: FavoritesStore
    private let searchDebounce: Duration
    
    private static let minimumQueryLength = 3

    // searchDebounce is injectable so unit tests don't have to wait for it.
    init(service: NewsServiceProtocol, favoritesStore: FavoritesStore,
         category: NewsCategory? = nil, searchDebounce: Duration = .milliseconds(800)) {
        self.service = service
        self.favoritesStore = favoritesStore
        self.category = category
        self.searchDebounce = searchDebounce
    }

    // MARK: - Loading

    // .task runs every time the tab appears; only the very first appearance should load.
    func loadInitialIfNeeded() async {
        guard state == .idle else { return }
        await refresh()
    }

    // Awaited by .refreshable, so the pull-to-refresh spinner stays until the request ends.
    func refresh() async {
        // A new first page makes any in-flight request obsolete.
        firstPageTask?.cancel()
        nextPageTask?.cancel()
        isLoadingNextPage = false

        let task = Task { await loadFirstPage() }
        firstPageTask = task
        await task.value
    }

    // Called from each row's onAppear; starts the next page when the last row becomes visible.
    func loadMoreIfNeeded(currentArticle: Article) {
        guard currentArticle.id == articles.last?.id,
              hasMorePages,
              !isLoadingNextPage,
              state == .loaded
        else { return }

        nextPageTask = Task { await loadNextPage() }
    }

    func selectCategory(_ newCategory: NewsCategory) async {
        guard newCategory != category else { return }
        category = newCategory
        await reloadFromScratch()
    }

    // MARK: - Favorites

    func isFavorite(_ article: Article) -> Bool {
        favoritesStore.isFavorite(article)
    }

    func toggleFavorite(_ article: Article) {
        do {
            try favoritesStore.toggle(article)
        } catch {
            errorMessage = "Couldn't update favorites. Please try again."
        }
    }

    // MARK: - Search

    // Waits for a pause in typing before requesting, so each keystroke doesn't
    // spend one of the 100 daily requests of the free plan.
    private func scheduleSearch() {
        searchTask?.cancel()

        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if !query.isEmpty && query.count < Self.minimumQueryLength { return }
        guard query != activeQuery else { return }

        searchTask = Task {
            try? await Task.sleep(for: searchDebounce)
            guard !Task.isCancelled else { return }

            activeQuery = query
            await reloadFromScratch()
        }
    }

    // MARK: - Private

    // A changed filter makes old results wrong, not just stale: clear them so the spinner shows.
    private func reloadFromScratch() async {
        articles = []
        hasMorePages = false
        await refresh()
    }

    private func loadFirstPage() async {
        // Keep the current list visible during pull to refresh; show a spinner only when empty.
        if articles.isEmpty {
            state = .loading
        }

        do {
            let page = try await fetchPage(1)
            try Task.checkCancellation()

            articles = Self.removingDuplicates(page.articles)
            currentPage = 1
            hasMorePages = page.hasMorePages
            state = articles.isEmpty ? .empty : .loaded
        } catch {
            guard !Self.isCancellation(error) else { return }

            let message = ErrorMessage.text(for: error)
            if articles.isEmpty {
                state = .failed(message)
            } else {
                // A failed refresh must not wipe out articles the user is already reading.
                errorMessage = message
            }
        }
    }

    private func loadNextPage() async {
        isLoadingNextPage = true
        defer { isLoadingNextPage = false }

        do {
            let page = try await fetchPage(currentPage + 1)
            try Task.checkCancellation()

            // Articles can shift between pages while new ones are published;
            // skipping known ids prevents duplicate rows.
            let knownIDs = Set(articles.map(\.id))
            articles += page.articles.filter { !knownIDs.contains($0.id) }
            currentPage += 1
            hasMorePages = page.hasMorePages
        } catch {
            guard !Self.isCancellation(error) else { return }
            errorMessage = ErrorMessage.text(for: error)
        }
    }

    private func fetchPage(_ page: Int) async throws -> ArticlesPage {
        if activeQuery.isEmpty {
            return try await service.topHeadlines(category: category, page: page)
        } else {
            return try await service.search(query: activeQuery, page: page)
        }
    }

    private static func removingDuplicates(_ articles: [Article]) -> [Article] {
        var seen = Set<URL>()
        return articles.filter { seen.insert($0.id).inserted }
    }

    private static func isCancellation(_ error: Error) -> Bool {
        error is CancellationError || (error as? URLError)?.code == .cancelled
    }
}
