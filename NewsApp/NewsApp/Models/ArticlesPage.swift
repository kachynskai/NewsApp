//
//  ArticlesPage.swift
//  NewsApp
//
//  Created by Iryna on 02.12.2026.
//

import Foundation

// one page of results plus whether it's worth asking for the next one
struct ArticlesPage {
    let articles: [Article]
    let hasMorePages: Bool
}
