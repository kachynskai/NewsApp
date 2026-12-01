//
//  AppConfig.swift
//  NewsApp
//
//  Created by Iryna on 01.12.2026.
//

import Foundation

// Reads values injected at build time
enum AppConfig {
    
    // Returns nil instead of crashing so a missing key surfaces as a regular error
    static let newsAPIKey: String? = {
        guard let key = Bundle.main.object(forInfoDictionaryKey: "NewsAPIKey") as? String,
              !key.isEmpty, key != "YOUR_API_KEY_HERE"
        else { return nil }
        
        return key
    }()
}
