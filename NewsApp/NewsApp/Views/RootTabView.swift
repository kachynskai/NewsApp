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
            //every tab keeps its own navigation history via own NavigationStack
            NavigationStack {
                HomeView()
            }
            .tabItem { Label("Home", systemImage: "house") }

            NavigationStack {
                CategoriesView()
            }
            .tabItem { Label("Categories", systemImage: "square.grid.2x2") }

            NavigationStack {
                FavoritesView()
            }
            .tabItem { Label("Favorites", systemImage: "bookmark") }
        }
    }
}

#Preview {
    RootTabView(dependencies: AppDependencies(inMemory: true))
}
