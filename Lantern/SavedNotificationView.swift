//
//  SavedNotificationView.swift
//  Lantern
//
//  Created by Leptos on 9/30/25.
//

import SwiftUI

struct SavedNotificationView: View {
    let name: String
    let starredNotifications: [StarredNotification]
    
    @State private var notificationObserver: SingleNotificationObserver
    
    init(name: String, starredNotifications: [StarredNotification]) {
        self.name = name
        self.starredNotifications = starredNotifications
        _notificationObserver = .init(wrappedValue: .init(notificationName: name))
    }
    
    var body: some View {
        SingleNotificationObserverView(starredNotifications: starredNotifications, notificationObserver: notificationObserver) {
            LabeledContent("Name", value: notificationObserver.notificationName)
        }
        .onChange(of: name) { oldValue, newValue in
            notificationObserver.notificationName = newValue
        }
    }
}

#Preview {
    SavedNotificationView(name: "null.leptos.Lantern.Preview", starredNotifications: [])
}
