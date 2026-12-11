//
//  Restaurant.swift
//  Milliways
//

import Foundation

struct Restaurant: Identifiable {
    let name: String
    let latitude: Double
    let longitude: Double

    var id: String { name }

    static let all = [
        Restaurant(name: "Milliways London", latitude: 51.5074, longitude: -0.1278),
        Restaurant(name: "Milliways New York", latitude: 40.7128, longitude: -74.0060),
        Restaurant(name: "Milliways Tokyo", latitude: 35.6762, longitude: 139.6503),
        Restaurant(name: "Milliways Sydney", latitude: -33.8688, longitude: 151.2093),
        Restaurant(name: "Milliways Groom Lake", latitude: 37.2514326, longitude: -115.8452064)
    ]

    static func nearest(latitude: Double, longitude: Double) -> Restaurant {
        all.min { first, second in
            first.distanceInKm(latitude: latitude, longitude: longitude) < second.distanceInKm(latitude: latitude, longitude: longitude)
        }!
    }

    // great-circle distance on a round Earth, the same formula as the Android app so both show the same number
    func distanceInKm(latitude: Double, longitude: Double) -> Double {
        let earthRadiusKm = 6371.0
        let latitudeDelta = (latitude - self.latitude) * .pi / 180
        let longitudeDelta = (longitude - self.longitude) * .pi / 180
        let a = pow(sin(latitudeDelta / 2), 2)
            + cos(self.latitude * .pi / 180) * cos(latitude * .pi / 180) * pow(sin(longitudeDelta / 2), 2)
        return 2 * earthRadiusKm * asin(min(1, sqrt(a)))
    }

    static func distanceText(km: Double) -> String {
        if km < 1 {
            return "Less than 1 km away"
        }
        return "\(Int(km.rounded())) km away"
    }
}
