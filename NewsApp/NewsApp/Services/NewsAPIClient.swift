//
//  NewsAPIClient.swift
//  NewsApp
//
//  Created by Iryna on 01.12.2026.
//

import Foundation

// thin transport layer: builds the request, checks the status, decodes DTOs
// knows nothing about Article or the UI
final class NewsAPIClient {

    private let apiKey: String?
    private let session: URLSession
    private let decoder = JSONDecoder()
    
    // session is injectable, so the client can be tested with stubbed responses
    init(apiKey: String?, session: URLSession = .shared) {
        self.apiKey = apiKey
        self.session = session
    }
    
    func fetch(_ endpoint: NewsEndpoint) async throws -> NewsResponseDTO {
        guard let apiKey else { throw NetworkError.missingAPIKey }
        
        let request = try endpoint.makeRequest(apiKey: apiKey)
        
        // offline, timeout and cancellation errors go up as is,
        // so a cancelled search isn't shown to the user as a failure
        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }
        
        guard (200..<300).contains(httpResponse.statusCode) else {
            // try? because the status code alone is still worth reporting
            let apiError = try? decoder.decode(APIErrorDTO.self, from: data)
            throw NetworkError.server(statusCode: httpResponse.statusCode,
                                      message: apiError?.message)
        }

        do {
            return try decoder.decode(NewsResponseDTO.self, from: data)
        } catch {
            throw NetworkError.decoding
        }
    }
}
