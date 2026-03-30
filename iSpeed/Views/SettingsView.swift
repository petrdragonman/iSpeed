import SwiftUI
import SwiftData

struct SettingsView: View {
    @AppStorage("userName") private var userName = "Paddler"
    @AppStorage("teamName") private var teamName = "Sydney Dragons"
    @AppStorage("restInterval") private var restInterval = 30
    @AppStorage("darkModeEnabled") private var darkModeEnabled = false
    @AppStorage("hapticFeedback") private var hapticFeedback = true

    @Environment(\.modelContext) private var modelContext

    var body: some View {
        NavigationStack {
            Form {
                Section("Profile") {
                    TextField("Name", text: $userName)
                    TextField("Team", text: $teamName)
                }

                Section("Training") {
                    Stepper("Rest interval: \(restInterval)s", value: $restInterval, in: 10...120, step: 5)
                }

                Section("Data") {
                    Button {
                        MockData.seed(into: modelContext)
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    } label: {
                        Label("Load Demo Data", systemImage: "square.and.arrow.down")
                    }

                    Button(role: .destructive) {
                        deleteAllSessions()
                    } label: {
                        Label("Delete All Sessions", systemImage: "trash")
                    }
                }

                Section("Preferences") {
                    Toggle("Dark mode", isOn: $darkModeEnabled)
                    Toggle("Haptic feedback", isOn: $hapticFeedback)
                }

                Section("About") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundStyle(.secondary)
                    }
                    Link("Report an Issue", destination: URL(string: "https://github.com/petrvalouch/ispeed/issues")!)
                }
            }
            .navigationTitle("Settings")
        }
    }

    private func deleteAllSessions() {
        try? modelContext.delete(model: TrainingSession.self)
    }
}

#Preview {
    SettingsView()
}
