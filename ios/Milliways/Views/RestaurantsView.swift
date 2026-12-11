//
//  RestaurantsView.swift
//  Milliways
//

import SwiftUI
import CoreLocation

struct RestaurantsView: View {
    @StateObject private var location = LocationFetcher(keepsUpdating: true)

    private var statusText: String {
        switch location.state {
        case .idle, .located:
            return "See which Milliways is closest to you"
        case .locating:
            return "Finding your location..."
        case .failed:
            return location.isDenied ? "Location is off" : "Couldn't get your location"
        }
    }

    var body: some View {
        List {
            Section(
                header: Text("Nearest to you"),
                footer: Text("Your location is only used on this device to measure the distance. It is never sent anywhere.")
            ) {
                if location.state == .located, let coordinate = location.lastLocation?.coordinate {
                    let nearest = Restaurant.nearest(latitude: coordinate.latitude, longitude: coordinate.longitude)
                    let km = nearest.distanceInKm(latitude: coordinate.latitude, longitude: coordinate.longitude)
                    Text(nearest.name)
                        .font(.headline)
                        .accessibilityIdentifier("nearest-name")
                    Text(Restaurant.distanceText(km: km))
                        .foregroundColor(.orange)
                        .accessibilityIdentifier("nearest-distance")
                } else {
                    Text(statusText)
                        .accessibilityIdentifier("nearest-status")
                    if location.state == .failed && location.isDenied {
                        Text("Allow location access for Milliways in Settings to find the nearest restaurant")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    Button(action: { location.fetch() }) {
                        Label("Use my location", systemImage: "location.fill")
                    }
                    .disabled(location.state == .locating)
                    .accessibilityIdentifier("use-my-location")
                }
            }

            Section(header: Text("All restaurants")) {
                ForEach(Restaurant.all) { restaurant in
                    Text(restaurant.name)
                }
            }
        }
        .navigationTitle("Find a Restaurant")
        .navigationBarTitleDisplayMode(.inline)
        .onDisappear {
            location.stop()
        }
    }
}
