//
//  EditNotificationView.swift
//  Lantern
//
//  Created by Leptos on 9/30/25.
//

import SwiftUI

struct EditNotificationView: View {
    @Binding var starredNames: [String]
    
    @State private var notificationObserver: SingleNotificationObserver = .init()
    
    var body: some View {
        SingleNotificationObserverView(starredNames: $starredNames, notificationObserver: notificationObserver) {
            TextField("Name", text: $notificationObserver.notificationName)
        }
    }
}

#Preview {
    @Previewable @State var starredNames: [String] = []
    EditNotificationView(starredNames: $starredNames)
}
