import Foundation
import CoreLocation

@Observable
class LocationManager: NSObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()

    var currentSpeed: Double = 0
    var totalDistance: Double = 0
    var latitude: Double?
    var longitude: Double?
    var authorizationStatus: CLAuthorizationStatus = .notDetermined

    private var lastLocation: CLLocation?

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.distanceFilter = kCLDistanceFilterNone
    }

    func checkAuthorization() {
        switch manager.authorizationStatus {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways:
            break
        default:
            break
        }
        authorizationStatus = manager.authorizationStatus
    }

    func startUpdating() {
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.startUpdatingLocation()
    }

    func stopUpdating() {
        manager.stopUpdatingLocation()
    }

    func pauseUpdating() {
        manager.desiredAccuracy = kCLLocationAccuracyReduced
    }

    func resumeUpdating() {
        manager.desiredAccuracy = kCLLocationAccuracyBest
    }

    func resetDistance() {
        totalDistance = 0
        lastLocation = nil
    }

    // MARK: - CLLocationManagerDelegate

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        for location in locations {
            guard location.horizontalAccuracy <= 30 else { continue }

            latitude = location.coordinate.latitude
            longitude = location.coordinate.longitude

            if location.speed >= 0 {
                currentSpeed = location.speed
            }

            if let last = lastLocation {
                let delta = location.distance(from: last)
                if delta > 0 && location.speed >= 0 {
                    totalDistance += delta
                }
            }
            lastLocation = location
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorizationStatus = manager.authorizationStatus
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("Location error: \(error.localizedDescription)")
    }
}
