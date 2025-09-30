//
//  ErrorView.swift
//  Lantern
//
//  Created by Leptos on 9/30/25.
//

import SwiftUI

struct ErrorView: View {
    let error: Error
    
    var body: some View {
        Text(error.localizedDescription)
            .padding()
            .foregroundStyle(.white)
            .background(.red, in: .rect(cornerRadius: 16))
    }
}

#Preview {
    ErrorView(error: CocoaError(.coderReadCorrupt))
        .scenePadding()
}
