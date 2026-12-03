//
//  Article.swift
//  NewsApp
//
//  Created by Iryna on 02.12.2026.
//

import Foundation

// app model used by views, view models and persistence
// required fields are non-optional, so incomplete articles never reach the UI
struct Article: Identifiable {
    let url: URL
    let title: String
    let summary: String?
    let author: String?
    let sourceName: String
    let imageURL: URL?
    let publishedAt: Date
    
    // NewsAPI has no article ids, but the url is unique and also works as the favorites key
    var id: URL { url }
}
