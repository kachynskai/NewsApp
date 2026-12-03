//
//  NewsAppApp.swift
//  NewsApp
//
//  Created by Iryna on 30.11.2026.
//

import SwiftUI

@main
struct NewsAppApp: App {
    // @State keeps one instance even if SwiftUI recreates this struct
    @State private var dependencies = AppDependencies()

    var body: some Scene {
        WindowGroup {
            RootTabView(dependencies: dependencies)
        }
    }
}
