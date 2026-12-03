//
//  FavoritesView.swift
//  NewsApp
//
//  Created by Iryna on 02.12.2026.
//

import SwiftUI

struct FavoritesView: View {
    @State private var viewModel: FavoritesViewModel
    @State private var selectedArticle: Article?

    init(viewModel: FavoritesViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        content
            .navigationTitle("Favorites")
            .navigationBarTitleDisplayMode(.inline)
            // Articles may have been saved on other tabs since the last visit.
            .onAppear {
                viewModel.reload()
            }
            .errorAlert(message: $viewModel.errorMessage)
            .sheet(item: $selectedArticle) { article in
                SafariView(url: article.url)
                    .ignoresSafeArea()
            }
    }

    @ViewBuilder
    private var content: some View {
        if viewModel.hasLoaded && viewModel.articles.isEmpty {
            ContentUnavailableView("No favorites yet", systemImage: "bookmark",
                                   description: Text("Tap the bookmark on any article to save it here."))
        } else {
            articleList
        }
    }

    private var articleList: some View {
        List {
            ForEach(viewModel.articles) { article in
                Button {
                    selectedArticle = article
                } label: {
                    ArticleRowView(
                        article: article,
                        isFavorite: true,
                        onToggleFavorite: { viewModel.remove(article) }
                    )
                }
                .buttonStyle(.plain)
                .onAppear {
                    viewModel.loadMoreIfNeeded(currentArticle: article)
                }
            }
            .onDelete { offsets in
                viewModel.remove(atOffsets: offsets)
            }
        }
        .listStyle(.plain)
        .refreshable {
            viewModel.reload()
        }
    }
}
