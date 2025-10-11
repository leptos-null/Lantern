//
//  LanternApp.swift
//  Lantern
//
//  Created by Leptos on 9/27/25.
//

import SwiftUI
import SwiftData

@main
struct LanternApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [
            StarredNotification.self
        ])
    }
}
