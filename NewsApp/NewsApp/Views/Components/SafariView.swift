//
//  SafariView.swift
//  NewsApp
//
//  Created by Iryna on 03.12.2026.
//

import SafariServices
import SwiftUI

// SwiftUI has no Safari view of its own, this bridges the UIKit controller
struct SafariView: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> SFSafariViewController {
        SFSafariViewController(url: url)
    }

    func updateUIViewController(_ controller: SFSafariViewController, context: Context) {}
}
