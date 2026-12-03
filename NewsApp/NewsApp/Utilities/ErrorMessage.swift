//
//  ErrorMessage.swift
//  NewsApp
//
//  Created by Iryna on 02.12.2026.
//

import Foundation

enum ErrorMessage {
    static func text(for error: Error) -> String {
        switch error {
        case NetworkError.missingAPIKey:
            return "API key is missing. Add it to Config/Secrets.xcconfig."
        case NetworkError.server(_, let message?):
            return message
        case NetworkError.server(let statusCode, nil):
            return "Server error (\(statusCode)). Please try again later."
        case let urlError as URLError where urlError.code == .notConnectedToInternet:
            return "You're offline. Check your connection and try again."
        default:
            return "Something went wrong. Please try again."
        }
    }
}
