//
//  Logger+Categories.swift
//  Lantern
//
//  Created by Leptos on 10/1/25.
//

import Foundation
import OSLog

extension Logger {
    static let darwinNotify: Self = .init(subsystem: "null.leptos.Lantern", category: "darwin_notify")
}
