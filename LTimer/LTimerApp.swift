//
//  LTimerApp.swift
//  LTimer
//
//  Created by Lewis Xinyu on 2026/2/13.
//

import SwiftUI
import SwiftData
@main
struct LTimerApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [ActivityLog.self, PlanSlot.self])
    }
}
