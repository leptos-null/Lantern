//
//  MultiNotificationObserver.swift
//  Lantern
//
//  Created by Leptos on 10/12/25.
//

import Foundation
import DarwinNotify

@MainActor
@Observable
final class MultiNotificationObserver {
    var names: [String] = []
    
    private var singleObservers: [String: SingleNotificationObserver] = [:]
    
    init(names: [String] = []) {
        self.names = names
        
        observeNamesChanges()
    }
    
    private func observeNamesChanges() {
        let names: [String] = withObservationTracking {
            self.names
        } onChange: { [weak self] in
            Task { @MainActor in
                self?.observeNamesChanges()
            }
        }
        
        var lookup = self.singleObservers
        var unusedKeys = Set(lookup.keys)
        for name in names {
            if unusedKeys.remove(name) == nil {
                lookup[name] = SingleNotificationObserver(notificationName: name)
            }
        }
        for unusedKey in unusedKeys {
            lookup.removeValue(forKey: unusedKey)
        }
        self.singleObservers = lookup
    }
    
    func stateObservations(for name: String) -> Result<[NotificationStateObservation], DarwinNotify.Status>? {
        singleObservers[name]?.stateObservations
    }
}
