//
//  CategoriesView.swift
//  NewsApp
//
//  Created by Iryna on 02.12.2026.
//

import SwiftUI

struct CategoriesView: View {
    @State private var viewModel: NewsFeedViewModel

    init(viewModel: NewsFeedViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NewsFeedView(
            viewModel: viewModel,
            emptyTitle: "No articles",
            emptyDescription: "There are no \(viewModel.category?.title ?? "") headlines right now."
        )
        // keeps the filter pinned above the list in every state, loading and errors included
        .safeAreaInset(edge: .top) {
            categoryPicker
        }
        .navigationTitle("Categories")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var categoryPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(NewsCategory.allCases) { category in
                    categoryChip(category)
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
        }
        .background(.bar)
    }

    private func categoryChip(_ category: NewsCategory) -> some View {
        let isSelected = category == viewModel.category

        return Button {
            Task { await viewModel.selectCategory(category) }
        } label: {
            Text(category.title)
                .font(.subheadline.weight(.medium))
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                // systemBackground flips with the theme: white on plum in light mode,
                // black on light plum in dark mode, so the text stays readable in both
                .foregroundStyle(isSelected ? Color(.systemBackground) : Color.primary)
                .background(isSelected ? Color.accentColor : Color.accentColor.opacity(0.12),
                            in: Capsule())
        }
        .buttonStyle(.plain)
        // voiceover reads "selected" for the active category
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
