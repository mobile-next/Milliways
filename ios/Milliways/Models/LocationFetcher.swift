//
//  LocationFetcher.swift
//  Milliways
//

import CoreLocation
import Combine

enum LocationState {
    case idle
    case locating
    case located
    case failed
}

class LocationFetcher: NSObject, ObservableObject, CLLocationManagerDelegate {
    static let groomLake = CLLocation(latitude: 37.2514326, longitude: -115.8452064)
    // simulated geolocation isn't always exact, so allow some slack
    static let groomLakeRadiusMeters: CLLocationDistance = 5000

    @Published var state: LocationState = .idle
    @Published var lastLocation: CLLocation?
    private let manager = CLLocationManager()
    // false asks for one location; true keeps reporting new ones until stop()
    private let keepsUpdating: Bool

    var isDenied: Bool {
        manager.authorizationStatus == .denied || manager.authorizationStatus == .restricted
    }

    var isAtGroomLake: Bool {
        guard let lastLocation else {
            return false
        }
        return lastLocation.distance(from: Self.groomLake) <= Self.groomLakeRadiusMeters
    }

    init(keepsUpdating: Bool = false) {
        self.keepsUpdating = keepsUpdating
        super.init()
        manager.delegate = self
    }

    func fetch() {
        state = .locating
        manager.requestWhenInUseAuthorization()
        requestLocation()
    }

    // only needed when keepsUpdating is true; a single request ends by itself
    func stop() {
        manager.stopUpdatingLocation()
    }

    private func requestLocation() {
        if keepsUpdating {
            manager.startUpdatingLocation()
        } else {
            manager.requestLocation()
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        lastLocation = locations.last
        state = .located
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        // requestLocation fails while the permission prompt is still up; wait for the answer instead
        if manager.authorizationStatus == .notDetermined {
            return
        }
        // continuous updates report this while they keep trying for a first location
        if keepsUpdating && (error as? CLError)?.code == .locationUnknown {
            return
        }
        state = .failed
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        guard state == .locating else {
            return
        }
        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            requestLocation()
        case .denied, .restricted:
            state = .failed
        default:
            break
        }
    }
}
