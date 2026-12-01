//
//  NewsResponseDTO.swift
//  NewsApp
//
//  Created by Iryna on 01.12.2026.
//

import Foundation

/*
Replicates the JSON structure from the NewsAPI. All fields are optional because
the documentation does not guarantee the presence of any of them except status
*/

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
