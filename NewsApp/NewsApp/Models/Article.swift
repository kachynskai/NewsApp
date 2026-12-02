//
//  Article.swift
//  NewsApp
//
//  Created by Iryna on 02.12.2026.
//

import Foundation

//model used by views and VM, required fields are non-optional
//so incomplete articles will not be displayed on UI
struct Article: Identifiable {
    let url: URL
    let title: String
    let summary: String?
    let author: String?
    let sourceName: String
    let imageURL: URL?
    let publishedAt: Date
    
    //NewsAPI has no article ids but the URL is unique
    var id: URL { url }
}
