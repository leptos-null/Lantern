//
//  EditNotificationView.swift
//  Lantern
//
//  Created by Leptos on 9/30/25.
//

import SwiftUI

struct EditNotificationView: View {
    let starredNotifications: [StarredNotification]
    
    @State private var notificationObserver: SingleNotificationObserver = .init()
    
    var body: some View {
        SingleNotificationObserverView(starredNotifications: starredNotifications, notificationObserver: notificationObserver) {
            TextField("Name", text: $notificationObserver.notificationName)
                .autocorrectionDisabled()
#if !os(macOS)
                .textInputAutocapitalization(.never)
#endif
        }
    }
}

#Preview {
    EditNotificationView(starredNotifications: [])
}
