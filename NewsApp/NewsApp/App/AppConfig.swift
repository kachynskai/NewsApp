//
//  AppConfig.swift
//  NewsApp
//
//  Created by Iryna on 01.12.2026.
//

import Foundation

// reads values injected at build time: xcconfig → Info.plist → Bundle
enum AppConfig {
    
    // nil instead of a crash, so a missing key shows up as a normal error on screen
    static let newsAPIKey: String? = {
        guard let key = Bundle.main.object(forInfoDictionaryKey: "NewsAPIKey") as? String,
              !key.isEmpty, key != "YOUR_API_KEY_HERE"
        else { return nil }
        
        return key
    }()
}
