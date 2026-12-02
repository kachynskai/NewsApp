//
//  PersistenceController.swift
//  NewsApp
//
//  Created by Iryna on 02.12.2026.
//

import Foundation
import CoreData
import OSLog

final class PersistenceController {
    
    let container: NSPersistentContainer
    private let logger = Logger(subsystem: "NewsApp", category: "Persistence")
    
    var viewContext: NSManagedObjectContext { container.viewContext }
    
    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "NewsApp")
        
        if inMemory {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }
        
        container.loadPersistentStores { [logger] _, error in
            if let error {
                logger.error("Failed to load persistent store: \(error.localizedDescription, privacy: .public)")
            }
        }
        
        // Saving already exist article update the stored row
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }
}
