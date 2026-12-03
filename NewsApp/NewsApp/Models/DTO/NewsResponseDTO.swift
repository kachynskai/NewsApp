//
//  NewsResponseDTO.swift
//  NewsApp
//
//  Created by Iryna on 01.12.2026.
//

import Foundation

// mirrors the NewsAPI json one to one, everything except status is optional
// because the docs don't guarantee any field, deciding what's usable is the mapper's job
struct NewsResponseDTO: Decodable {
    let status: String
    let totalResults: Int?
    let articles: [ArticleDTO]?
}

struct ArticleDTO: Decodable {
    let source: SourceDTO?
    let author: String?
    let title: String?
    let description: String?
    let url: String?
    let urlToImage: String?
    let publishedAt: String?
}

struct SourceDTO: Decodable {
    let name: String?
}
