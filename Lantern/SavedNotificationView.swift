//
//  SavedNotificationView.swift
//  Lantern
//
//  Created by Leptos on 9/30/25.
//

import SwiftUI

struct SavedNotificationView: View {
    let name: String
    @Binding var starredNames: [String]
    
    @State private var notificationObserver: SingleNotificationObserver
    
    init(name: String, starredNames: Binding<[String]>) {
        self.name = name
        self._starredNames = starredNames
        _notificationObserver = .init(wrappedValue: .init(notificationName: name))
    }
    
    var body: some View {
        SingleNotificationObserverView(starredNames: $starredNames, notificationObserver: notificationObserver) {
            LabeledContent("Name", value: notificationObserver.notificationName)
        }
        .onChange(of: name) { oldValue, newValue in
            notificationObserver.notificationName = newValue
        }
    }
}

#Preview {
    @Previewable @State var starredNames: [String] = []
    SavedNotificationView(name: "null.leptos.Lantern.Preview", starredNames: $starredNames)
}
