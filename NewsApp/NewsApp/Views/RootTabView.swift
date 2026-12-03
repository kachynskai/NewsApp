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
            // each tab owns its NavigationStack, so switching tabs keeps every tab's own history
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
