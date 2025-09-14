//
//  Item.swift
//  HR_Tracker_3
//
//  Created by Admin on 14.09.2025.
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
