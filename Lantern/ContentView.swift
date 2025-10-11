//
//  ContentView.swift
//  Lantern
//
//  Created by Leptos on 9/27/25.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    enum Selection: Hashable {
        case edit
        case saved(String)
    }
    
    @Query(sort: \StarredNotification.starredDate, order: .reverse) private var starredNotifications: [StarredNotification]
    
    @State private var selected: Selection = .edit
    
    var body: some View {
        NavigationSplitView {
            List(selection: $selected) {
                Section {
                    Label("New", systemImage: "pencil")
                        .id(Selection.edit)
                }
                
                Section {
                    ForEach(starredNotifications) { starredNotification in
                        Text(starredNotification.name)
                            .monospaced()
                            .id(Selection.saved(starredNotification.name))
                    }
                }
            }
            .animation(.default, value: starredNotifications)
        } detail: {
            switch selected {
            case .edit:
                EditNotificationView(starredNotifications: starredNotifications)
            case .saved(let name):
                SavedNotificationView(name: name, starredNotifications: starredNotifications)
            }
        }
    }
}
