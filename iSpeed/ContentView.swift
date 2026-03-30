//
//  ContentView.swift
//  iSpeed
//
//  Created by Petr Valouch on 30/3/2026.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            DashboardView()
                .tabItem {
                    Label("Dashboard", systemImage: "gauge.open.with.lines.needle.67percent.and.arrowtriangle")
                }

            SessionsView()
                .tabItem {
                    Label("Sessions", systemImage: "water.waves")
                }

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
        }
    }
}

#Preview {
    ContentView()
}
