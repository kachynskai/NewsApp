//
//  AppDependencies.swift
//  NewsApp
//
//  Created by Iryna on 02.12.2026.
//

import Foundation

// every long-lived dependency is created here once
@MainActor
final class AppDependencies {
    let newsService: NewsServiceProtocol
    let favoritesStore: FavoritesStore

    private let persistence: PersistenceController

    init(inMemory: Bool = false) {
        persistence = PersistenceController(inMemory: inMemory)

        let client = NewsAPIClient(apiKey: AppConfig.newsAPIKey)
        newsService = NewsService(client: client)

        let repository = FavoritesRepository(context: persistence.viewContext)
        favoritesStore = FavoritesStore(repository: repository)
    }
}
