//
//  FavoriteArticle+CoreDataProperties.swift
//  NewsApp
//
//  Created by Iryna on 02.12.2026.
//
//

public import Foundation
public import CoreData


public typealias FavoriteArticleCoreDataPropertiesSet = NSSet

extension FavoriteArticle {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<FavoriteArticle> {
        return NSFetchRequest<FavoriteArticle>(entityName: "FavoriteArticle")
    }

    @NSManaged nonisolated public var url: String?
    @NSManaged nonisolated public var title: String?
    @NSManaged nonisolated public var summary: String?
    @NSManaged nonisolated public var author: String?
    @NSManaged nonisolated public var sourceName: String?
    @NSManaged nonisolated public var imageURL: String?
    @NSManaged nonisolated public var publishedAt: Date?
    @NSManaged nonisolated public var savedAt: Date?

}

extension FavoriteArticle : Identifiable {

}
