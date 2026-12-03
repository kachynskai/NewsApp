//
//  APIErrorDTO.swift
//  NewsApp
//
//  Created by Iryna on 01.12.2026.
//

import Foundation

// NewsAPI's own error body that comes with 4xx/5xx codes,
// decoding it lets us show the server's message instead of a generic one
struct APIErrorDTO: Decodable {
    let status: String
    let code: String?
    let message: String?
}
