//
//  SingleNotificationObserver.swift
//  Lantern
//
//  Created by Leptos on 10/1/25.
//

import Foundation
import DarwinNotify
import OSLog

@MainActor
@Observable
final class SingleNotificationObserver {
    static let logger: Logger = .init(subsystem: "null.leptos.Lantern", category: "SingleNotificationObserver")
    
    var notificationName: String
    
    private(set) var stateObservations: Result<[NotificationStateObservation], DarwinNotify.Status>?
    
    private(set) var notificationPostError: Swift.Error?
    
    @ObservationIgnored
    private var notificationToken: DarwinNotify.Token = .invalid
    
    init(notificationName: String = "") {
        self.notificationName = notificationName
        
        updateStateObservations()
    }
    
    private func updateStateObservations() {
        let name = withObservationTracking {
            DarwinNotify.Name(rawValue: notificationName)
        } onChange: { [weak self] in
            Task<Void, Never> { @MainActor in
                self?.updateStateObservations()
            }
        }
        
        self.notificationPostError = nil
        
        let previousToken = self.notificationToken
        if DarwinNotify.isTokenValid(previousToken) {
            do {
                try DarwinNotify.cancel(token: previousToken)
            } catch {
                Logger.darwinNotify.error("DarwinNotify.cancel -> \(error as NSError)")
            }
        }
        
        do {
            let token = try DarwinNotify.registerDispatch(name: name, queue: .main) { [weak self] token in
                self?.appendStateObservation(token: token, name: name, reason: .received)
            }
            self.notificationToken = token
            self.stateObservations = .success([])
            self.appendStateObservation(token: token, name: name, reason: .probe)
        } catch {
            Logger.darwinNotify.error("DarwinNotify.registerDispatch -> \(error as NSError)")
            self.notificationToken = .invalid
            self.stateObservations = .failure(error)
        }
    }
    
    private func appendStateObservation(token: DarwinNotify.Token, name: DarwinNotify.Name, reason: NotificationStateObservation.Reason) {
        let state: Result<UInt64, DarwinNotify.Status>
        let now: Date
        do {
            let value = try DarwinNotify.getState(token: token)
            now = .init()
            state = .success(value)
        } catch {
            now = .init()
            Logger.darwinNotify.error("DarwinNotify.getState -> \(error as NSError)")
            state = .failure(error)
        }
        
        guard token == self.notificationToken else {
            Self.logger.notice("\(#function) token did not match current token")
            return
        }
        guard case .success(var observations) = self.stateObservations else {
            Self.logger.error("Expected: case .success = stateObservations")
            return
        }
        observations.append(.init(id: .init(), date: now, name: name, reason: reason, state: state))
        self.stateObservations = .success(observations)
    }
    
    func postNotification() {
        self.notificationPostError = nil
        do {
            try DarwinNotify.post(name: .init(rawValue: notificationName))
        } catch {
            Logger.darwinNotify.error("DarwinNotify.post -> \(error as NSError)")
            self.notificationPostError = error
        }
    }
    
    isolated deinit {
        let previousToken = self.notificationToken
        if DarwinNotify.isTokenValid(previousToken) {
            do {
                try DarwinNotify.cancel(token: previousToken)
            } catch {
                Logger.darwinNotify.error("DarwinNotify.cancel -> \(error as NSError)")
            }
        }
    }
}
