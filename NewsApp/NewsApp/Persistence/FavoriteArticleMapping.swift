//
//  FavoriteArticleMapping.swift
//  NewsApp
//
//  Created by Iryna on 02.12.2026.
//

import Foundation

extension FavoriteArticle {
    
    var article: Article? {
        guard let urlString = url, let articleURL = URL(string: urlString),
              let title, let sourceName, let publishedAt
        else {return nil}
        
        return Article(url: articleURL, title: title, summary: summary, author: author, sourceName: sourceName, imageURL: imageURL.flatMap {URL(string: $0)}, publishedAt: publishedAt)
    }
    
    func update(from article: Article) {
        
        url = article.url.absoluteString
        title = article.title
        summary = article.summary
        author = article.author
        sourceName = article.sourceName
        imageURL = article.imageURL?.absoluteString
        publishedAt = article.publishedAt
        
        if savedAt == nil {
            savedAt = Date()
        }
    }
}
