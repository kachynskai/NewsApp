//
//  RootTabView.swift
//  NewsApp
//
//  Created by Iryna on 02.12.2026.
//

import SwiftUI

struct RootTabView: View {
    let dependencies: AppDependencies

    var body: some View {
        TabView {
            // Each tab owns its NavigationStack, so every tab keeps its own
            // navigation history when the user switches between them.
            NavigationStack {
                HomeView(viewModel: NewsFeedViewModel(
                    service: dependencies.newsService,
                    favoritesStore: dependencies.favoritesStore
                ))
            }
            .tabItem {
                Label("Home", systemImage: "house")
            }

            NavigationStack {
                CategoriesView(viewModel: NewsFeedViewModel(
                    service: dependencies.newsService,
                    favoritesStore: dependencies.favoritesStore,
                    category: .business
                ))
            }
            .tabItem {
                Label("Categories", systemImage: "square.grid.2x2")
            }

            NavigationStack {
                FavoritesView(viewModel: FavoritesViewModel(
                    favoritesStore: dependencies.favoritesStore
                ))
            }
            .tabItem {
                Label("Favorites", systemImage: "bookmark")
            }
        }
    }
}
