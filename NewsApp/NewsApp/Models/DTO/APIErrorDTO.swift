//
//  APIErrorDTO.swift
//  NewsApp
//
//  Created by Iryna on 01.12.2026.
//

import Foundation

// Custom error format in the News API

struct APIErrorDTO: Decodable {
    let status: String
    let code: String?
    let message: String?
}
