import SwiftUI
import SwiftData
import CoreLocation

struct SummaryView: View {
    let tracker: SessionTracker
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var locationName: String = "Resolving location..."
    @State private var notes: String = ""
    @State private var isSaving = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    sessionTypeHeader

                    statsSection

                    locationSection

                    notesSection
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Session Summary")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Discard") {
                        tracker.reset()
                        dismiss()
                    }
                    .foregroundStyle(.red)
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        saveSession()
                    } label: {
                        if isSaving {
                            ProgressView()
                        } else {
                            Text("Save")
                                .fontWeight(.semibold)
                        }
                    }
                    .disabled(isSaving)
                }
            }
            .onAppear {
                resolveLocation()
            }
        }
    }

    private var sessionTypeHeader: some View {
        HStack {
            Image(systemName: sessionTypeIcon)
                .font(.title2)
                .foregroundStyle(sessionTypeColor)
            Text(tracker.sessionType.rawValue)
                .font(.title3)
                .fontWeight(.semibold)
            Spacer()
            Text(Date.now.formatted(date: .abbreviated, time: .shortened))
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(.background)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private var statsSection: some View {
        VStack(spacing: 0) {
            summaryRow(icon: "clock", label: "Duration", value: formatTime(tracker.totalDuration))
            Divider().padding(.leading, 44)
            summaryRow(icon: "ruler", label: "Distance", value: String(format: "%.2f km", tracker.distanceKm))
            Divider().padding(.leading, 44)
            summaryRow(icon: "speedometer", label: "Avg Speed", value: String(format: "%.1f km/h", tracker.averageSpeedKmh))
            Divider().padding(.leading, 44)
            summaryRow(icon: "bolt.fill", label: "Max Speed", value: String(format: "%.1f km/h", tracker.maxSpeed))
            Divider().padding(.leading, 44)
            summaryRow(icon: "timer", label: "Avg Pace", value: averagePace)
            Divider().padding(.leading, 44)
            summaryRow(icon: "flame.fill", label: "Calories", value: "\(tracker.estimatedCalories) kcal")
        }
        .padding()
        .background(.background)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private var locationSection: some View {
        HStack {
            Image(systemName: "mappin.and.ellipse")
                .foregroundStyle(.secondary)
            Text(locationName)
                .font(.subheadline)
            Spacer()
        }
        .padding()
        .background(.background)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private var notesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Notes")
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundStyle(.secondary)
            TextField("Add session notes...", text: $notes, axis: .vertical)
                .lineLimit(3...6)
                .padding()
                .background(.background)
                .clipShape(RoundedRectangle(cornerRadius: 14))
        }
    }

    private func summaryRow(icon: String, label: String, value: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .frame(width: 24)
            Text(label)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.headline)
                .fontWeight(.semibold)
                .fontDesign(.monospaced)
        }
        .padding(.vertical, 10)
    }

    private var sessionTypeColor: Color {
        switch tracker.sessionType {
        case .race: return .red
        case .training: return .blue
        case .interval: return .orange
        case .endurance: return .green
        }
    }

    private var sessionTypeIcon: String {
        switch tracker.sessionType {
        case .race: return "flag.checkered"
        case .training: return "figure.paddling"
        case .interval: return "arrow.triangle.2.circlepath"
        case .endurance: return "infinity"
        }
    }

    private var averagePace: String {
        guard tracker.distanceKm > 0, tracker.totalDuration > 0 else { return "--:--" }
        let paceSeconds = (tracker.totalDuration / (tracker.distanceKm * 2))
        let minutes = Int(paceSeconds) / 60
        let seconds = Int(paceSeconds) % 60
        return String(format: "%d:%02d /500m", minutes, seconds)
    }

    private func resolveLocation() {
        guard let lat = tracker.locationManager.latitude,
              let lon = tracker.locationManager.longitude else {
            locationName = "No location data"
            return
        }

        let clLocation = CLLocation(latitude: lat, longitude: lon)
        let geocoder = CLGeocoder()
        geocoder.reverseGeocodeLocation(clLocation) { placemarks, _ in
            if let placemark = placemarks?.first {
                let components = [placemark.name, placemark.locality, placemark.administrativeArea]
                    .compactMap { $0 }
                locationName = components.isEmpty ? "Unknown location" : components.joined(separator: ", ")
            } else {
                locationName = String(format: "%.4f, %.4f", lat, lon)
            }
        }
    }

    private func saveSession() {
        isSaving = true

        let session = TrainingSession(
            date: .now,
            distanceMeters: tracker.distanceKm * 1000,
            durationSeconds: tracker.totalDuration,
            averagePaceSeconds: tracker.totalDuration > 0 ? tracker.totalDuration / (tracker.distanceKm * 2) : 0,
            caloriesBurned: tracker.estimatedCalories,
            sessionType: tracker.sessionType,
            latitude: tracker.locationManager.latitude,
            longitude: tracker.locationManager.longitude,
            maxSpeed: tracker.maxSpeed,
            notes: notes
        )

        modelContext.insert(session)

        do {
            try modelContext.save()
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        } catch {
            print("Failed to save: \(error)")
            UINotificationFeedbackGenerator().notificationOccurred(.error)
        }

        tracker.reset()
        dismiss()
    }

    private func formatTime(_ time: TimeInterval) -> String {
        let hours = Int(time) / 3600
        let minutes = (Int(time) % 3600) / 60
        let seconds = Int(time) % 60
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        }
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
