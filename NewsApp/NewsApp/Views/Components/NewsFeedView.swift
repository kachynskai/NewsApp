//
//  NewsFeedView.swift
//  NewsApp
//
//  Created by Iryna on 03.12.2026.
//

import SwiftUI

// list UI shared by Home and Categories: loading, empty and error states,
// pagination, pull to refresh and opening an article in Safari
struct NewsFeedView: View {
    // @Bindable because the parent screen owns the view model, this view only needs bindings
    @Bindable var viewModel: NewsFeedViewModel
    let emptyTitle: String
    let emptyDescription: String

    @State private var selectedArticle: Article?

    var body: some View {
        content
            .task {
                await viewModel.loadInitialIfNeeded()
            }
            .errorAlert(message: $viewModel.errorMessage)
            .sheet(item: $selectedArticle) { article in
                SafariView(url: article.url)
                    .ignoresSafeArea()
            }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle, .loading:
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .empty:
            ContentUnavailableView(emptyTitle, systemImage: "newspaper",
                                   description: Text(emptyDescription))
        case .failed(let message):
            ContentUnavailableView {
                Label("Couldn't load news", systemImage: "wifi.exclamationmark")
            } description: {
                Text(message)
            } actions: {
                Button("Retry") {
                    Task { await viewModel.refresh() }
                }
            }
        case .loaded:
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
                        isFavorite: viewModel.isFavorite(article),
                        onToggleFavorite: { viewModel.toggleFavorite(article) }
                    )
                }
                .buttonStyle(.plain)
                .onAppear {
                    viewModel.loadMoreIfNeeded(currentArticle: article)
                }
            }

            if viewModel.isLoadingNextPage {
                ProgressView()
                    .frame(maxWidth: .infinity)
                    .listRowSeparator(.hidden)
            }
        }
        .listStyle(.plain)
        .refreshable {
            await viewModel.refresh()
        }
    }
}
