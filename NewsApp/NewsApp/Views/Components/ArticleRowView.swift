//
//  ArticleRowView.swift
//  NewsApp
//
//  Created by Iryna on 02.12.2026.
//

import SwiftUI

struct ArticleRowView: View {
    let article: Article
    let isFavorite: Bool
    let onToggleFavorite: () -> Void

    // grows with dynamic type, so the image keeps up with bigger text
    @ScaledMetric(relativeTo: .headline) private var thumbnailSize: CGFloat = 88

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            thumbnail

            VStack(alignment: .leading, spacing: 6) {
                metadata

                Text(article.title)
                    .font(.headline)
                    .lineLimit(3)

                if let summary = article.summary {
                    Text(summary)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
            }

            Spacer(minLength: 0)

            Button(action: onToggleFavorite) {
                Image(systemName: isFavorite ? "bookmark.fill" : "bookmark")
                    .font(.title3)
                    // 44pt is apple's minimum comfortable tap target
                    .frame(width: 44, height: 44)
            }
            // without it tapping anywhere in a list row would trigger the button
            .buttonStyle(.borderless)
            .accessibilityLabel(isFavorite ? "Remove from favorites" : "Add to favorites")
        }
        .padding(.vertical, 6)
        // makes the whole row tappable, empty space included
        .contentShape(Rectangle())
    }

    // same "source • time" line as in the reddit app
    private var metadata: some View {
        HStack(spacing: 4) {
            Text(article.sourceName)
                .fontWeight(.semibold)
                .foregroundStyle(.tint)
                .lineLimit(1)
            Text("•")
            Text(article.publishedAt, format: .relative(presentation: .named))
        }
        .font(.caption)
        .foregroundStyle(.secondary)
    }

    private var thumbnail: some View {
        AsyncImage(url: article.imageURL) { phase in
            if let image = phase.image {
                image
                    .resizable()
                    .scaledToFill()
            } else {
                // same placeholder while loading, on failure, or when there's no image at all
                Color.accentColor.opacity(0.08)
                    .overlay {
                        Image(systemName: "newspaper")
                            .foregroundStyle(.tint.opacity(0.5))
                    }
            }
        }
        .frame(width: thumbnailSize, height: thumbnailSize)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}
