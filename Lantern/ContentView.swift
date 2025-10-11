//
//  ContentView.swift
//  Lantern
//
//  Created by Leptos on 9/27/25.
//

import SwiftUI

struct ContentView: View {
    enum Selection: Hashable {
        case edit
        case saved(String)
    }
    
    // TODO: persist across app launches
    @State private var starredNames: [String] = []
    @State private var selected: Selection = .edit
    
    var body: some View {
        NavigationSplitView {
            List(selection: $selected) {
                Section {
                    Label("New", systemImage: "pencil")
                        .id(Selection.edit)
                }
                
                Section {
                    ForEach(starredNames, id: \.self) { name in
                        Text(name)
                            .monospaced()
                            .id(Selection.saved(name))
                    }
                }
            }
            .animation(.default, value: starredNames)
        } detail: {
            switch selected {
            case .edit:
                EditNotificationView(starredNames: $starredNames)
            case .saved(let name):
                SavedNotificationView(name: name, starredNames: $starredNames)
            }
        }
    }
}
