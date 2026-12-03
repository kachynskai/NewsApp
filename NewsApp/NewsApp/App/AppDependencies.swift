//
//  AppDependencies.swift
//  NewsApp
//
//  Created by Iryna on 02.12.2026.
//

import Foundation

// composition root: every long-lived dependency is created here once
// and passed down through initializers, no global singletons
@MainActor
final class AppDependencies {
    let newsService: NewsServiceProtocol
    let favoritesStore: FavoritesStore

    // nobody reads it, but the store's context lives only as long as the container
    private let persistence: PersistenceController

    // inMemory is for previews, so they never touch real favorites
    init(inMemory: Bool = false) {
        persistence = PersistenceController(inMemory: inMemory)

        let client = NewsAPIClient(apiKey: AppConfig.newsAPIKey)
        newsService = NewsService(client: client)

        let repository = FavoritesRepository(context: persistence.viewContext)
        favoritesStore = FavoritesStore(repository: repository)
    }
}
