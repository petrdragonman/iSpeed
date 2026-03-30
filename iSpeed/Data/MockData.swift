import Foundation
import SwiftData

enum MockData {
    static func seed(into context: ModelContext) {
        let descriptor = FetchDescriptor<TrainingSession>()
        let count = (try? context.fetchCount(descriptor)) ?? 0
        guard count == 0 else { return }

        for session in sessions {
            context.insert(session)
        }
        try? context.save()
    }

    static let sessions: [TrainingSession] = [
        TrainingSession(
            date: Calendar.current.date(byAdding: .day, value: 0, to: .now)!,
            distanceMeters: 1500,
            durationSeconds: 720,
            averagePaceSeconds: 48,
            caloriesBurned: 96,
            sessionType: .race,
            latitude: -33.8568,
            longitude: 151.2153,
            maxSpeed: 11.8,
            notes: "Sydney Harbour race - strong finish"
        ),
        TrainingSession(
            date: Calendar.current.date(byAdding: .day, value: -2, to: .now)!,
            distanceMeters: 3200,
            durationSeconds: 1560,
            averagePaceSeconds: 48.8,
            caloriesBurned: 208,
            sessionType: .training,
            latitude: -33.8136,
            longitude: 151.0030,
            maxSpeed: 10.9,
            notes: "Parramatta River - technique drills"
        ),
        TrainingSession(
            date: Calendar.current.date(byAdding: .day, value: -4, to: .now)!,
            distanceMeters: 2000,
            durationSeconds: 1020,
            averagePaceSeconds: 51,
            caloriesBurned: 136,
            sessionType: .interval,
            latitude: -33.8660,
            longitude: 151.1480,
            maxSpeed: 11.2,
            notes: "Iron Cove intervals - 8x250m"
        ),
        TrainingSession(
            date: Calendar.current.date(byAdding: .day, value: -6, to: .now)!,
            distanceMeters: 5000,
            durationSeconds: 2580,
            averagePaceSeconds: 51.6,
            caloriesBurned: 344,
            sessionType: .endurance,
            latitude: -33.8580,
            longitude: 151.2100,
            maxSpeed: 10.4,
            notes: "Long distance - steady pace"
        ),
        TrainingSession(
            date: Calendar.current.date(byAdding: .day, value: -8, to: .now)!,
            distanceMeters: 1500,
            durationSeconds: 690,
            averagePaceSeconds: 46,
            caloriesBurned: 92,
            sessionType: .race,
            latitude: -33.7950,
            longitude: 150.6650,
            maxSpeed: 12.3,
            notes: "Nepean River race - PB!"
        ),
        TrainingSession(
            date: Calendar.current.date(byAdding: .day, value: -10, to: .now)!,
            distanceMeters: 2800,
            durationSeconds: 1380,
            averagePaceSeconds: 49.3,
            caloriesBurned: 184,
            sessionType: .training,
            latitude: -33.8136,
            longitude: 151.0030,
            maxSpeed: 10.6,
            notes: "Parramatta River - paddle technique"
        ),
        TrainingSession(
            date: Calendar.current.date(byAdding: .day, value: -12, to: .now)!,
            distanceMeters: 1600,
            durationSeconds: 840,
            averagePaceSeconds: 52.5,
            caloriesBurned: 112,
            sessionType: .training,
            latitude: -33.9150,
            longitude: 151.1090,
            maxSpeed: 10.1,
            notes: "Cooks River - easy paddle"
        ),
        TrainingSession(
            date: Calendar.current.date(byAdding: .day, value: -14, to: .now)!,
            distanceMeters: 4200,
            durationSeconds: 2100,
            averagePaceSeconds: 50,
            caloriesBurned: 280,
            sessionType: .endurance,
            latitude: -33.8660,
            longitude: 151.1480,
            maxSpeed: 10.8,
            notes: "Iron Cove - endurance set"
        )
    ]
}
