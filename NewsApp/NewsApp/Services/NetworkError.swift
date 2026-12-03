//
//  NetworkError.swift
//  NewsApp
//
//  Created by Iryna on 01.12.2026.
//

import Foundation

// Equatable so tests can check the exact case
// URLSession errors aren't wrapped here, callers need to tell a cancelled request apart
enum NetworkError: Error, Equatable {
    case missingAPIKey
    case invalidURL
    case invalidResponse
    case server(statusCode: Int, message: String?)
    case decoding
}
