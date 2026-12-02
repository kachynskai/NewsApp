//
//  FavoritesRepository.swift
//  NewsApp
//
//  Created by Iryna on 02.12.2026.
//

import Foundation
import CoreData

//for testing logic without CoreData
protocol FavoritesRepositoryProtocol {
    
    func fetchPage(offset: Int, limit: Int) throws -> [Article]
    func fetchSavedURLs() throws -> Set<URL>
    func save(_ article: Article) throws
    func delete(url: URL) throws
}


final class FavoritesRepository: FavoritesRepositoryProtocol {
    
    private let context: NSManagedObjectContext
    
    init(context: NSManagedObjectContext) {
        self.context = context
    }
    
    func fetchPage(offset: Int, limit: Int) throws -> [Article] {
        
        let request: NSFetchRequest<FavoriteArticle> = FavoriteArticle.fetchRequest()
        
        request.sortDescriptors = [NSSortDescriptor(keyPath: \FavoriteArticle.savedAt, ascending: false)]
        request.fetchOffset = offset
        request.fetchLimit = limit
        
        return try context.fetch(request).compactMap { $0.article }
    }
    
    
    func fetchSavedURLs() throws -> Set<URL> {
        
        let request: NSFetchRequest<FavoriteArticle> = FavoriteArticle.fetchRequest()
        
        let objects = try context.fetch(request)
        
        return Set(objects.compactMap { $0.url.flatMap { URL(string: $0) } })
        
    }
    
    func save(_ article: Article) throws {
        
        let object = try existingObject(for: article.url) ?? FavoriteArticle(context: context)
        
        object.update(from: article)
        
        try saveContext()
    }
    
    func delete(url: URL) throws {
        
        guard let object = try existingObject(for: url) else { return }
        
        context.delete(object)
        
        try saveContext()
    }
    
    private func existingObject(for url: URL) throws -> FavoriteArticle? {
        
        let request: NSFetchRequest<FavoriteArticle> = FavoriteArticle.fetchRequest()
        
        request.predicate = NSPredicate(format: "url == %@", url.absoluteString)
        request.fetchLimit = 1
        
        return try context.fetch(request).first
    }
    
    private func saveContext() throws {
        
        do {
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
    }
}
