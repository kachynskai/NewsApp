//
//  HomeView.swift
//  NewsApp
//
//  Created by Iryna on 02.12.2026.
//

import SwiftUI

struct HomeView: View {
    // the view owns its view model, @State keeps it alive across re-renders
    @State private var viewModel: NewsFeedViewModel

    init(viewModel: NewsFeedViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NewsFeedView(
            viewModel: viewModel,
            emptyTitle: viewModel.activeQuery.isEmpty ? "No articles" : "No results",
            emptyDescription: viewModel.activeQuery.isEmpty
                ? "There are no top headlines right now."
                : "Nothing matches “\(viewModel.activeQuery)”."
        )
        .navigationTitle("Home")
        .navigationBarTitleDisplayMode(.inline)
        .searchable(text: $viewModel.searchText,
                    placement: .navigationBarDrawer(displayMode: .always),
                    prompt: "Search news")
    }
}
