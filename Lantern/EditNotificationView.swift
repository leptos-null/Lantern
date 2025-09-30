//
//  EditNotificationView.swift
//  Lantern
//
//  Created by Leptos on 9/30/25.
//

import SwiftUI
import DarwinNotify
import OSLog

@MainActor
@Observable
private final class EditNotificationViewModel {
    var notificationName: String = ""
    
    private(set) var stateObservations: Result<[NotificationStateObservation], DarwinNotify.Status>?
    
    private(set) var notificationPostError: Swift.Error?
    
    @ObservationIgnored
    private var notificationToken: DarwinNotify.Token = .invalid
    
    init() {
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
            var states: [NotificationStateObservation] = [] {
                didSet {
                    self.stateObservations = .success(states)
                }
            }
            
            let token = try DarwinNotify.registerDispatch(name: name, queue: .main) { token in
                states.append(.querying(token: token, name: name, reason: .received))
            }
            self.notificationToken = token
            states.append(.querying(token: token, name: name, reason: .probe))
        } catch {
            Logger.darwinNotify.error("DarwinNotify.registerDispatch -> \(error as NSError)")
            self.notificationToken = .invalid
            self.stateObservations = .failure(error)
        }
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
}

struct EditNotificationView: View {
    @State private var viewModel: EditNotificationViewModel = .init()
    
    var body: some View {
        Form {
            Section {
                TextField("Name", text: $viewModel.notificationName)
            }
            
            Section {
                if let error = viewModel.notificationPostError {
                    ErrorView(error: error)
                }
                
                Button("Post") {
                    viewModel.postNotification()
                }
            }
            
            Section("States") {
                switch viewModel.stateObservations {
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
        .animation(.default, value: viewModel.stateObservations?.map { $0.map(\.id) })
        .formStyle(.grouped)
    }
}

#Preview {
    EditNotificationView()
}
