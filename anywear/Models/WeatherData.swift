//
//  WeatherData.swift
//  anywear
//
//  Weather data model from Open-Meteo API
//

import Foundation

struct WeatherData: Codable {
    let latitude: Double
    let longitude: Double
    let timezone: String
    let daily: DailyWeather?

    struct DailyWeather: Codable {
        let time: [String]
        let temperature2mMax: [Double?]?
        let temperature2mMin: [Double?]?
        let weatherCode: [Int?]?
        let precipitationSum: [Double?]?
        let windSpeed10mMax: [Double?]??

        enum CodingKeys: String, CodingKey {
            case time
            case temperature2mMax = "temperature_2m_max"
            case temperature2mMin = "temperature_2m_min"
            case weatherCode = "weather_code"
            case precipitationSum = "precipitation_sum"
            case windSpeed10mMax = "wind_speed_10m_max"
        }
    }

    func weatherDescription(for date: Date) -> String? {
        guard let daily = daily,
              let index = daily.time.firstIndex(of: ISO8601DateFormatter().string(from: date)),
              let code = daily.weatherCode?[index] else {
            return nil
        }
        return weatherCodeDescription(code)
    }

    func temperature(for date: Date) -> String? {
        guard let daily = daily,
              let index = daily.time.firstIndex(of: ISO8601DateFormatter().string(from: date)) else {
            return nil
        }

        let max = daily.temperature2mMax?[index]
        let min = daily.temperature2mMin?[index]

        if let max = max, let min = min {
            return "\(Int(min))° - \(Int(max))°"
        } else if let max = max {
            return "\(Int(max))°"
        } else if let min = min {
            return "\(Int(min))°"
        }
        return nil
    }

    private func weatherCodeDescription(_ code: Int) -> String {
        switch code {
        case 0:
            return "Clear sky"
        case 1, 2, 3:
            return "Partly cloudy"
        case 45, 48:
            return "Foggy"
        case 51, 53, 55:
            return "Drizzle"
        case 56, 57:
            return "Freezing drizzle"
        case 61, 63, 65:
            return "Rain"
        case 66, 67:
            return "Freezing rain"
        case 71, 73, 75:
            return "Snow"
        case 77:
            return "Snow grains"
        case 80, 81, 82:
            return "Rain showers"
        case 85, 86:
            return "Snow showers"
        case 95:
            return "Thunderstorm"
        case 96, 99:
            return "Thunderstorm with hail"
        default:
            return "Unknown"
        }
    }

    func weatherModifier() -> String? {
        guard let code = daily?.weatherCode?.first else { return nil }

        switch code {
        case 0:
            return "sunny, clear conditions"
        case 1, 2, 3:
            return "partly cloudy"
        case 45, 48:
            return "foggy, low visibility"
        case 51, 53, 55, 61, 63, 65, 80, 81, 82:
            return "rainy, bring umbrella"
        case 56, 57, 66, 67:
            return "freezing rain, heavy layers needed"
        case 71, 73, 75, 77, 85, 86:
            return "snowy, winter attire"
        case 95, 96, 99:
            return "thunderstorm, stay indoors"
        default:
            return nil
        }
    }

    func temperatureModifier() -> String? {
        guard let max = daily?.temperature2mMax?.first,
              let min = daily?.temperature2mMin?.first,
              let maxValue = max,
              let minValue = min else {
            return nil
        }

        let avg = (maxValue + minValue) / 2

        switch avg {
        case ..<5:
            return "very cold temperatures, heavy winter coat, gloves, and scarf recommended"
        case 5..<15:
            return "cool temperatures, layered clothing and light jacket suggested"
        case 15..<25:
            return "mild and comfortable weather, light layers perfect"
        case 25..<35:
            return "warm weather, breathable fabrics recommended"
        default:
            return "hot temperatures, lightweight and loose clothing advised"
        }
    }
}
