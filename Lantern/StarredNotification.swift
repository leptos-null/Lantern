//
//  StarredNotification.swift
//  Lantern
//
//  Created by Leptos on 10/11/25.
//

import Foundation
import SwiftData

@Model
class StarredNotification {
    @Attribute(.unique) var name: String
    
    var starredDate: Date
    
    init(name: String, starredDate: Date) {
        self.name = name
        self.starredDate = starredDate
    }
}
