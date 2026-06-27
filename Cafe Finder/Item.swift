//
//  Item.swift
//  Cafe Finder
//
//  Created by Krishantha Sunil Premaretna on 2026-06-26.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
