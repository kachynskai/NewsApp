//
//  NetworkError.swift
//  NewsApp
//
//  Created by Iryna on 01.12.2026.
//

import Foundation

enum NetworkError: Error, Equatable {
    case missingAPIKey
    case invalidURL
    case invalidResponse
    case server(statusCode: Int, message: String?)
    case decoding
}
