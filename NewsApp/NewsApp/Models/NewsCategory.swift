//
//  NewsCategory.swift
//  NewsApp
//
//  Created by Iryna on 01.12.2026.
//

import Foundation

// raw values must match the category parameter of the API exactly
enum NewsCategory: String, CaseIterable, Identifiable {
    case business, entertainment, general, health, science, sports, technology
    
    var id: String { rawValue }
    
    // display name, kept separate from rawValue
    var title: String { rawValue.capitalized }
}
