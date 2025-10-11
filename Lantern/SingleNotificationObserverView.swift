//
//  SingleNotificationObserverView.swift
//  Lantern
//
//  Created by Leptos on 10/1/25.
//

import SwiftUI

struct SingleNotificationObserverView<NameView: View>: View {
    @Binding var starredNames: [String]
    
    let notificationObserver: SingleNotificationObserver
    
    let nameContent: () -> NameView
    
    private var isStarred: Bool {
        starredNames.contains(notificationObserver.notificationName)
    }
    
    var body: some View {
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
        .navigationTitle(notificationObserver.notificationName)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                let isStarred = self.isStarred
                Button(isStarred ? "Remove star" : "Add star", systemImage: isStarred ? "star.fill" : "star") {
                    if isStarred {
                        starredNames.removeAll(where: { $0 == notificationObserver.notificationName })
                    } else {
                        starredNames.append(notificationObserver.notificationName)
                    }
                }
                .symbolRenderingMode(.multicolor)
            }
        }
    }
}

#Preview {
    @Previewable @State var starredNames: [String] = []
    @Previewable @State var notificationObserver: SingleNotificationObserver = .init()
    
    SingleNotificationObserverView(starredNames: $starredNames, notificationObserver: notificationObserver) {
        TextField("Name", text: $notificationObserver.notificationName)
    }
}
