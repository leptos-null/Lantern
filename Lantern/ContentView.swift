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
    
    @State private var selected: Selection? = .edit
    
    var body: some View {
        NavigationSplitView {
            List(selection: $selected) {
                NavigationLink(value: Selection.edit) {
                    Label("New", systemImage: "pencil")
                }
                
                Section {
                    ForEach(starredNotifications) { starredNotification in
                        NavigationLink(value: Selection.saved(starredNotification.name)) {
                            Text(starredNotification.name)
                                .monospaced()
                        }
                    }
                } header: {
                    Label("Starred", systemImage: "star.fill")
                        .symbolRenderingMode(.multicolor)
                }
            }
            .animation(.default, value: starredNotifications)
            .navigationTitle("Lantern")
        } detail: {
            switch selected {
            case .edit:
                EditNotificationView(starredNotifications: starredNotifications)
            case .saved(let name):
                SavedNotificationView(name: name, starredNotifications: starredNotifications)
            case nil:
                ContentUnavailableView {
                    Text("No selection")
                }
            }
        }
    }
}
