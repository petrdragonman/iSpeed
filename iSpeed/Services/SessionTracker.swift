import Foundation
import SwiftData

@Observable
class SessionTracker {
    enum State {
        case idle, running, paused, finished
    }

    var state: State = .idle
    var elapsedTime: TimeInterval = 0
    var sessionType: SessionType = .training
    var maxSpeed: Double = 0

    let locationManager = LocationManager()

    private var timer: Timer?
    private var sessionStart: Date?
    private var accumulatedTime: TimeInterval = 0

    var isRunning: Bool { state == .running }
    var isPaused: Bool { state == .paused }

    var totalDuration: TimeInterval {
        switch state {
        case .finished: return accumulatedTime
        default: return elapsedTime
        }
    }

    var currentSpeedKmh: Double {
        max(locationManager.currentSpeed * 3.6, 0)
    }

    var currentPacePer500m: String {
        guard locationManager.currentSpeed > 0.1 else { return "--:--" }
        let paceSeconds = 500.0 / locationManager.currentSpeed
        let minutes = Int(paceSeconds) / 60
        let seconds = Int(paceSeconds) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    var averageSpeedKmh: Double {
        guard elapsedTime > 0 else { return 0 }
        return (locationManager.totalDistance / elapsedTime) * 3.6
    }

    var distanceKm: Double {
        locationManager.totalDistance / 1000
    }

    var estimatedCalories: Int {
        Int(totalDuration / 60 * 8)
    }

    func start() {
        locationManager.checkAuthorization()
        locationManager.resetDistance()
        locationManager.startUpdating()

        sessionStart = Date()
        accumulatedTime = 0
        elapsedTime = 0
        maxSpeed = 0

        startTimer()
        state = .running
    }

    func pause() {
        timer?.invalidate()
        timer = nil
        accumulatedTime = elapsedTime
        locationManager.pauseUpdating()
        state = .paused
    }

    func resume() {
        sessionStart = Date()
        locationManager.resumeUpdating()
        startTimer()
        state = .running
    }

    func stop() {
        timer?.invalidate()
        timer = nil
        accumulatedTime = elapsedTime
        locationManager.stopUpdating()
        state = .finished
    }

    func reset() {
        timer?.invalidate()
        timer = nil
        state = .idle
        elapsedTime = 0
        accumulatedTime = 0
        maxSpeed = 0
        sessionStart = nil
        locationManager.resetDistance()
        locationManager.stopUpdating()
    }

    private func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            guard let self, let start = self.sessionStart else { return }
            self.elapsedTime = self.accumulatedTime + Date().timeIntervalSince(start)

            let speed = self.locationManager.currentSpeed * 3.6
            if speed > self.maxSpeed {
                self.maxSpeed = speed
            }
        }
    }
}
