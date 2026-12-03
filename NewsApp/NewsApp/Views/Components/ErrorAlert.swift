//
//  ErrorAlert.swift
//  NewsApp
//
//  Created by Iryna on 02.12.2026.
//

import SwiftUI

extension View {
    // .alert needs a Bool binding; this derives it from an optional message
    // and clears the message when the alert is dismissed.
    func errorAlert(message: Binding<String?>) -> some View {
        alert(
            "Error",
            isPresented: Binding(
                get: { message.wrappedValue != nil },
                set: { isPresented in
                    if !isPresented { message.wrappedValue = nil }
                }
            )
        ) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(message.wrappedValue ?? "")
        }
    }
}
