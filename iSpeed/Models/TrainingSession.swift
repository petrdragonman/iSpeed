import Foundation
import SwiftData

@Model
class TrainingSession {
    @Attribute(.unique) var id: UUID
    var date: Date
    var distanceMeters: Double
    var durationSeconds: TimeInterval
    var averagePaceSeconds: Double
    var caloriesBurned: Int
    var sessionTypeRaw: String
    var latitude: Double?
    var longitude: Double?
    var maxSpeed: Double
    var notes: String

    init(
        date: Date = .now,
        distanceMeters: Double,
        durationSeconds: TimeInterval,
        averagePaceSeconds: Double,
        caloriesBurned: Int,
        sessionType: SessionType,
        latitude: Double? = nil,
        longitude: Double? = nil,
        maxSpeed: Double = 0,
        notes: String = ""
    ) {
        self.id = UUID()
        self.date = date
        self.distanceMeters = distanceMeters
        self.durationSeconds = durationSeconds
        self.averagePaceSeconds = averagePaceSeconds
        self.caloriesBurned = caloriesBurned
        self.sessionTypeRaw = sessionType.rawValue
        self.latitude = latitude
        self.longitude = longitude
        self.maxSpeed = maxSpeed
        self.notes = notes
    }

    var sessionType: SessionType {
        SessionType(rawValue: sessionTypeRaw) ?? .training
    }

    var formattedDuration: String {
        let minutes = Int(durationSeconds) / 60
        let seconds = Int(durationSeconds) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    var formattedPace: String {
        guard averagePaceSeconds > 0 else { return "--:--" }
        let minutes = Int(averagePaceSeconds) / 60
        let seconds = Int(averagePaceSeconds) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    var formattedDistance: String {
        if distanceMeters >= 1000 {
            return String(format: "%.1f km", distanceMeters / 1000)
        }
        return String(format: "%.0f m", distanceMeters)
    }

    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }

    var shortDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd MMM"
        return formatter.string(from: date)
    }

    var formattedMaxSpeed: String {
        String(format: "%.1f km/h", maxSpeed)
    }

    var formattedAverageSpeed: String {
        guard durationSeconds > 0 else { return "0.0 km/h" }
        let avgSpeed = (distanceMeters / durationSeconds) * 3.6
        return String(format: "%.1f km/h", avgSpeed)
    }

    var displayLocation: String {
        if let lat = latitude, let lon = longitude {
            return String(format: "%.4f, %.4f", lat, lon)
        }
        return "No location"
    }
}

enum SessionType: String, CaseIterable {
    case training = "Training"
    case race = "Race"
    case interval = "Intervals"
    case endurance = "Endurance"
}
