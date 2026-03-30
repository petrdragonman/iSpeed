//
//  iSpeedApp.swift
//  iSpeed
//
//  Created by Petr Valouch on 30/3/2026.
//

import SwiftUI
import SwiftData

@main
struct iSpeedApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: TrainingSession.self)
    }
}
