//
//  Location.swift
//  anywear
//
//  Represents a location for weather data
//

import Foundation

struct Location: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let latitude: Double
    let longitude: Double
    let country: String

    static let popularCities: [Location] = [
        Location(name: "New York", latitude: 40.7128, longitude: -74.0060, country: "USA"),
        Location(name: "Los Angeles", latitude: 34.0522, longitude: -118.2437, country: "USA"),
        Location(name: "London", latitude: 51.5074, longitude: -0.1278, country: "UK"),
        Location(name: "Paris", latitude: 48.8566, longitude: 2.3522, country: "France"),
        Location(name: "Tokyo", latitude: 35.6762, longitude: 139.6503, country: "Japan"),
        Location(name: "Sydney", latitude: -33.8688, longitude: 151.2093, country: "Australia"),
        Location(name: "Dubai", latitude: 25.2048, longitude: 55.2708, country: "UAE"),
        Location(name: "Singapore", latitude: 1.3521, longitude: 103.8198, country: "Singapore"),
        Location(name: "Hong Kong", latitude: 22.3193, longitude: 114.1694, country: "China"),
        Location(name: "Berlin", latitude: 52.5200, longitude: 13.4050, country: "Germany")
    ]

    var displayName: String {
        "\(name), \(country)"
    }
}
