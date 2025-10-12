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
    
    @State private var searchText: String = ""
    @State private var selected: Set<Selection> = [.edit]
    
    @Environment(\.modelContext) private var modelContext
    
    var body: some View {
        NavigationSplitView {
            let searchText = self.searchText
            let isFiltering = !searchText.isEmpty
            let filteredNotifications = !isFiltering
                ? starredNotifications
                : starredNotifications.filter { starredNotification in
                    starredNotification.name.localizedCaseInsensitiveContains(searchText)
                }
            
            Group {
                if isFiltering, filteredNotifications.isEmpty {
                    ContentUnavailableView.search(text: searchText)
                } else {
                    List(selection: $selected) {
                        if !isFiltering {
                            NavigationLink(value: Selection.edit) {
                                Label("New", systemImage: "pencil")
                            }
                        }
                        
                        if !starredNotifications.isEmpty {
                            Section {
                                ForEach(filteredNotifications) { starredNotification in
                                    NavigationLink(value: Selection.saved(starredNotification.name)) {
                                        Text(starredNotification.name)
                                            .monospaced()
                                    }
                                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                        // use `swipeActions` instead of `onDelete` since there are other items in this List.
                                        // `onDelete` provides indices relative to the entire List, so we'd have to offset those other items.
                                        Button("Delete", systemImage: "trash", role: .destructive) {
                                            modelContext.delete(starredNotification)
                                        }
                                    }
                                }
                            } header: {
                                Label("Starred", systemImage: "star.fill")
                                    .symbolRenderingMode(.multicolor)
                            }
                        }
                    }
                }
            }
            .animation(.default, value: filteredNotifications)
            .navigationTitle("Lantern")
            .searchable(text: $searchText)
        } detail: {
            if selected.count > 1 {
                let names: [String] = selected.compactMap { selectedRow in
                    switch selectedRow {
                    case .edit: nil
                    case .saved(let name): name
                    }
                }
                
                MultiNotificationObserverView(names: names)
            } else {
                switch selected.first {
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
}
