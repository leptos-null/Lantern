//
//  NotificationStateObservationView.swift
//  Lantern
//
//  Created by Leptos on 9/30/25.
//

import SwiftUI
import DarwinNotify

struct NotificationStateObservationView: View {
    let observation: NotificationStateObservation
    
    var showName: Bool = false
    
    private var reasonString: String {
        switch observation.reason {
        case .probe: "Checked"
        case .received: "Received"
        }
    }
    
    var body: some View {
        VStack(alignment: .leading) {
            HStack(alignment: .bottom, spacing: 16) {
                Text(observation.date, format: .dateTime.hour().minute().second().secondFraction(.fractional(4)))
                    .monospacedDigit()
                
                if showName {
                    Text(observation.name.rawValue)
                        .monospaced()
                }
                
                Text(reasonString)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            
            switch observation.state {
            case .success(let value):
                LabeledContent("Decimal") {
                    Text(String(value, radix: 10))
                        .monospaced()
                        .textSelection(.enabled)
                }
                LabeledContent("Hexadecimal") {
                    Text("0x" + String(value, radix: 0x10))
                        .monospaced()
                        .textSelection(.enabled)
                }
                LabeledContent("Binary") {
                    Text("0b" + String(value, radix: 0b10))
                        .monospaced()
                        .textSelection(.enabled)
                }
            case .failure(let status):
                ErrorView(error: status)
            }
        }
    }
}

#Preview {
    List {
        NotificationStateObservationView(observation: .init(id: .init(), date: .init(), name: "null.leptos.Lantern.Preview", reason: .probe, state: .success(0)))
        NotificationStateObservationView(observation: .init(id: .init(), date: .init(), name: "null.leptos.Lantern.Preview", reason: .probe, state: .failure(.notAuthorized)))
        NotificationStateObservationView(observation: .init(id: .init(), date: .init(), name: "null.leptos.Lantern.Preview", reason: .received, state: .success(0)))
    }
}
