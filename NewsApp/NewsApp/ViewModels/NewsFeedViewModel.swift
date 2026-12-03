//
//  NewsFeedViewModel.swift
//  NewsApp
//
//  Created by Iryna on 02.12.2026.
//

import Foundation

// shared by Home (search) and Categories (category filter): both are paginated
// remote lists that differ only in which filter is applied
@MainActor
@Observable
final class NewsFeedViewModel {
    
    // what the screen shows, one enum so impossible combos like "loading and failed" can't happen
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
    // the query current results belong to, lags behind searchText by the debounce delay
    private(set) var activeQuery = ""
    // non-blocking errors (next page, favorites) shown as an alert over the list
    var errorMessage: String?

    // bound to the search field, every change restarts the debounce timer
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

    // 1-2 letters match almost everything and just waste a request
    private static let minimumQueryLength = 3

    // searchDebounce is injectable, so tests don't have to wait for it
    // 800 ms is enough to finish erasing or retyping a word
    init(service: NewsServiceProtocol, favoritesStore: FavoritesStore,
         category: NewsCategory? = nil, searchDebounce: Duration = .milliseconds(800)) {
        self.service = service
        self.favoritesStore = favoritesStore
        self.category = category
        self.searchDebounce = searchDebounce
    }

    // MARK: - Loading

    // .task runs every time the tab appears, only the first time should load
    func loadInitialIfNeeded() async {
        guard state == .idle else { return }
        await refresh()
    }

    // awaited by .refreshable, so the spinner stays until the request ends
    func refresh() async {
        // a new first page makes anything still in flight obsolete,
        // otherwise an old page could land on top of fresh results
        firstPageTask?.cancel()
        nextPageTask?.cancel()
        isLoadingNextPage = false

        let task = Task { await loadFirstPage() }
        firstPageTask = task
        await task.value
    }

    // called from each row's onAppear, kicks off the next page once the last row shows up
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

    // waits for a pause in typing, so each keystroke doesn't burn one of
    // the 100 daily requests of the free plan
    private func scheduleSearch() {
        // cancel first: erasing "apple" to "ap" should also kill the pending search for "app"
        searchTask?.cancel()

        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)

        // too short to search, keep whatever is on screen instead of reloading headlines
        if !query.isEmpty && query.count < Self.minimumQueryLength { return }
        guard query != activeQuery else { return }

        searchTask = Task {
            // a new keystroke cancels this task, sleep throws and we bail out below
            try? await Task.sleep(for: searchDebounce)
            guard !Task.isCancelled else { return }

            activeQuery = query
            await reloadFromScratch()
        }
    }

    // MARK: - Private

    // a new filter makes old results wrong, not just stale, so clear them and show the spinner
    private func reloadFromScratch() async {
        articles = []
        hasMorePages = false
        await refresh()
    }

    private func loadFirstPage() async {
        // keep the list visible during pull to refresh, spinner only when there's nothing to show
        if articles.isEmpty {
            state = .loading
        }

        do {
            let page = try await fetchPage(1)
            // the response may arrive right after cancel(), it must not overwrite newer results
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
                // a failed refresh shouldn't wipe out what the user is already reading
                errorMessage = message
            }
        }
    }

    private func loadNextPage() async {
        isLoadingNextPage = true
        // resets the flag on every exit path, so pagination can't get stuck
        defer { isLoadingNextPage = false }

        do {
            let page = try await fetchPage(currentPage + 1)
            try Task.checkCancellation()

            // articles shift between pages when new ones get published,
            // skipping known ids avoids duplicate rows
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

    // cancelling is expected (new search, refresh), not something to show the user
    private static func isCancellation(_ error: Error) -> Bool {
        error is CancellationError || (error as? URLError)?.code == .cancelled
    }
}
