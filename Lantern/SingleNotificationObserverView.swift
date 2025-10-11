//
//  SingleNotificationObserverView.swift
//  Lantern
//
//  Created by Leptos on 10/1/25.
//

import SwiftUI
import SwiftData

struct SingleNotificationObserverView<NameView: View>: View {
    let starredNotifications: [StarredNotification]
    
    let notificationObserver: SingleNotificationObserver
    
    let nameContent: () -> NameView
    
    @Environment(\.modelContext) private var modelContext
    
    var body: some View {
        let notificationName = notificationObserver.notificationName
        
        Form {
            Section {
                nameContent()
            }
            
            Section {
                if let error = notificationObserver.notificationPostError {
                    ErrorView(error: error)
                }
                
                Button("Post") {
                    notificationObserver.postNotification()
                }
            }
            
            Section("States") {
                switch notificationObserver.stateObservations {
                case .success(let observations):
                    ForEach(observations.reversed()) { observation in
                        NotificationStateObservationView(observation: observation)
                    }
                case .failure(let error):
                    ErrorView(error: error)
                case .none:
                    EmptyView()
                }
            }
        }
        .animation(.default, value: notificationObserver.stateObservations?.map { $0.map(\.id) })
        .formStyle(.grouped)
        .navigationTitle(notificationName.isEmpty ? "New" : notificationName)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                let starredNotification = starredNotifications.first { note in
                    note.name == notificationName
                }
                
                let isStarred: Bool = (starredNotification != nil)
                Button(isStarred ? "Remove star" : "Add star", systemImage: isStarred ? "star.fill" : "star") {
                    if let starredNotification {
                        modelContext.delete(starredNotification)
                    } else {
                        let newStar = StarredNotification(name: notificationName, starredDate: .now)
                        modelContext.insert(newStar)
                    }
                }
                .symbolRenderingMode(.multicolor)
            }
        }
    }
}

#Preview {
    @Previewable @State var notificationObserver: SingleNotificationObserver = .init()
    
    SingleNotificationObserverView(starredNotifications: [], notificationObserver: notificationObserver) {
        TextField("Name", text: $notificationObserver.notificationName)
    }
}
