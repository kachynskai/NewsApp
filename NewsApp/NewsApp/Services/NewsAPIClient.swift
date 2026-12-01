//
//  NewsAPIClient.swift
//  NewsApp
//
//  Created by Iryna on 01.12.2026.
//

import Foundation

final class NewsAPIClient {
    
    private let apiKey: String?
    private let session: URLSession
    private let decoder = JSONDecoder()
    
    init(apiKey: String?, session: URLSession = .shared) {
        self.apiKey = apiKey
        self.session = session
    }
    
    func fetch(_ endpoint: NewsEndpoint) async throws -> NewsResponseDTO {
        guard let apiKey else { throw NetworkError.missingAPIKey }
        
        let request = try endpoint.makeRequest(apiKey: apiKey)
        
        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }
        
        guard (200..<300).contains(httpResponse.statusCode) else {
            // UA: try? — якщо тіло помилки не розпізналося, все одно повертаємо статус-код.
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
