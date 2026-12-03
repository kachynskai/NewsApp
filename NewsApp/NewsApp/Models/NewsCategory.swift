//
//  NewsCategory.swift
//  NewsApp
//
//  Created by Iryna on 01.12.2026.
//

import Foundation

enum NewsCategory: String, CaseIterable, Identifiable{
    case business, entertainment, general, health, science, sports, technology
    
    var id: String { rawValue }
    
    var title: String { rawValue.capitalized }
}
