//
//  PersistenceController.swift
//  NewsApp
//
//  Created by Iryna on 02.12.2026.
//

import Foundation
import CoreData
import OSLog

// owns the Core Data stack, NSManagedObject never leaves the Persistence folder
final class PersistenceController {
    
    private let container: NSPersistentContainer
    private let logger = Logger(subsystem: "NewsApp", category: "Persistence")
    
    var viewContext: NSManagedObjectContext { container.viewContext }
    
    init(inMemory: Bool = false) {
        // has to match the .xcdatamodeld file name
        container = NSPersistentContainer(name: "NewsApp")
        
        // /dev/null keeps the store in memory only, for previews and tests
        if inMemory {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }
        
        // favorites aren't critical for reading news, so log instead of crashing,
        // any later save will fail with an error the UI can show
        container.loadPersistentStores { [logger] _, error in
            if let error {
                logger.error("Failed to load persistent store: \(error.localizedDescription, privacy: .public)")
            }
        }
        
        // saving an already stored url updates the row instead of failing on the unique constraint
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }
}
