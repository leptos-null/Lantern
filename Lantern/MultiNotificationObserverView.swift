//
//  MultiNotificationObserverView.swift
//  Lantern
//
//  Created by Leptos on 10/12/25.
//

import SwiftUI

struct MultiNotificationObserverView: View {
    let names: [String]
    
    @State private var notificationObserver: MultiNotificationObserver
    
    init(names: [String] = []) {
        self.names = names
        
        _notificationObserver = .init(initialValue: .init(names: names))
    }
    
    var body: some View {
        let allStateObservations = names
            .flatMap { (name: String) -> [NotificationStateObservation] in
                guard case .success(let observations) = notificationObserver.stateObservations(for: name) else {
                    return []
                }
                return observations
            }
            .sorted(using: KeyPathComparator(\.date, order: .reverse))
        
        Form {
            Section("Observing") {
                ForEach(names, id: \.self) { name in
                    HStack {
                        Text(name)
                        Spacer()
                        
                        Group {
                            let notificationObserving = notificationObserver.stateObservations(for: name)
                            switch notificationObserving {
                            case .success:
                                EmptyView() // happy path
                            case .failure:
                                Label("Error observing", systemImage: "exclamationmark.octagon")
                                    .symbolRenderingMode(.multicolor)
                            case nil:
                                Label("Not observing", systemImage: "exclamationmark.triangle")
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .labelStyle(.iconOnly)
                    }
                }
            }
            
            Section("States") {
                ForEach(allStateObservations) { observation in
                    NotificationStateObservationView(observation: observation, showName: true)
                }
            }
        }
        .animation(.default, value: allStateObservations.map(\.id))
        .formStyle(.grouped)
        .navigationTitle("Multiple")
        .onChange(of: names) { oldValue, newValue in
            notificationObserver.names = newValue
        }
    }
}

#Preview {
    MultiNotificationObserverView(names: [
        "null.leptos.Lantern.Preview.one",
        "null.leptos.Lantern.Preview.two",
        "null.leptos.Lantern.Preview.three",
    ])
}
