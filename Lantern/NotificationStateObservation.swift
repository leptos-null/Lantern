//
//  NotificationStateObservation.swift
//  Lantern
//
//  Created by Leptos on 9/30/25.
//

import Foundation
import DarwinNotify

struct NotificationStateObservation: Identifiable {
    enum Reason {
        case probe
        case received
    }
    
    let id: UUID
    
    let date: Date
    let name: DarwinNotify.Name
    let reason: Reason
    
    let state: Result<UInt64, DarwinNotify.Status>
}

extension NotificationStateObservation {
    static func querying(token: DarwinNotify.Token, name: DarwinNotify.Name, reason: Reason) -> Self {
        let state: Result<UInt64, DarwinNotify.Status> = .init { () throws(DarwinNotify.Status) -> UInt64 in
            try DarwinNotify.getState(token: token)
        }
        let now = Date()
        
        return .init(id: .init(), date: now, name: name, reason: reason, state: state)
    }
}
