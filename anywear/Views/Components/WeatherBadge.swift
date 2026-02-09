//
//  WeatherBadge.swift
//  anywear
//
//  Badge component for displaying weather information
//

import SwiftUI

struct WeatherBadge: View {
    let weatherData: WeatherData
    let date: Date

    var body: some View {
        HStack(spacing: 12) {
            weatherIcon

            VStack(alignment: .leading, spacing: 4) {
                if let temp = weatherData.temperature(for: date) {
                    Text(temp)
                        .font(.title3.weight(.bold))
                }

                if let description = weatherData.weatherDescription(for: date) {
                    Text(description)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            Spacer()

            if let weatherModifier = weatherData.weatherModifier() {
                VStack(alignment: .trailing, spacing: 4) {
                    Image(systemName: "lightbulb.fill")
                        .foregroundColor(.yellow)

                    Text(weatherModifier)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.trailing)
                }
            }
        }
        .padding()
        .background(Color.orange.opacity(0.1))
        .cornerRadius(12)
    }

    private var weatherIcon: some View {
        Group {
            if let description = weatherData.weatherDescription(for: date) {
                Image(systemName: iconName(for: description))
                    .font(.title)
                    .foregroundColor(.orange)
                    .frame(width: 44, height: 44)
                    .background(Color.orange.opacity(0.15))
                    .clipShape(Circle())
            }
        }
    }

    private func iconName(for description: String) -> String {
        switch description.lowercased() {
        case let x where x.contains("clear"):
            return "sun.max.fill"
        case let x where x.contains("partly"):
            return "cloud.sun.fill"
        case let x where x.contains("cloud"):
            return "cloud.fill"
        case let x where x.contains("rain"):
            return "cloud.rain.fill"
        case let x where x.contains("drizzle"):
            return "cloud.drizzle.fill"
        case let x where x.contains("snow"):
            return "snowflake"
        case let x where x.contains("thunder"):
            return "cloud.bolt.fill"
        case let x where x.contains("fog"):
            return "cloud.fog.fill"
        default:
            return "cloud.fill"
        }
    }
}

#Preview {
    WeatherBadge(
        weatherData: WeatherData(
            latitude: -33.8688,
            longitude: 151.2093,
            timezone: "Australia/Sydney",
            daily: WeatherData.DailyWeather(
                time: ["2024-12-18"],
                temperature2mMax: [28],
                temperature2mMin: [22],
                weatherCode: [1],
                precipitationSum: [0],
                windSpeed10mMax: [15]
            )
        ),
        date: Date()
    )
    .padding()
}
