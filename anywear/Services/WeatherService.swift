//
//  WeatherService.swift
//  anywear
//
//  Open-Meteo API integration for weather data
//

import Foundation

enum WeatherError: Error, LocalizedError {
    case invalidURL
    case networkError(Error)
    case decodingError(Error)
    case noData

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid weather service URL"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .decodingError(let error):
            return "Failed to parse weather data: \(error.localizedDescription)"
        case .noData:
            return "No weather data available for this location"
        }
    }
}

final class WeatherService {
    static let shared = WeatherService()

    private let baseURL = "https://api.open-meteo.com/v1/forecast"
    private let session = URLSession.shared

    private init() {}

    func fetchWeather(
        latitude: Double,
        longitude: Double,
        date: Date,
        completion: @escaping (Result<WeatherData, WeatherError>) -> Void
    ) {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"

        let startDate = dateFormatter.string(from: date)
        let endDate = dateFormatter.string(from: date)

        var components = URLComponents(string: baseURL)
        components?.queryItems = [
            URLQueryItem(name: "latitude", value: String(latitude)),
            URLQueryItem(name: "longitude", value: String(longitude)),
            URLQueryItem(name: "start_date", value: startDate),
            URLQueryItem(name: "end_date", value: endDate),
            URLQueryItem(name: "daily", value: "temperature_2m_max,temperature_2m_min,weather_code,precipitation_sum,wind_speed_10m_max"),
            URLQueryItem(name: "timezone", value: "auto")
        ]

        guard let url = components?.url else {
            completion(.failure(.invalidURL))
            return
        }

        let task = session.dataTask(with: url) { data, response, error in
            if let error = error {
                DispatchQueue.main.async {
                    completion(.failure(.networkError(error)))
                }
                return
            }

            guard let data = data else {
                DispatchQueue.main.async {
                    completion(.failure(.noData))
                }
                return
            }

            do {
                let decoder = JSONDecoder()
                let weatherData = try decoder.decode(WeatherData.self, from: data)
                DispatchQueue.main.async {
                    completion(.success(weatherData))
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(.decodingError(error)))
                }
            }
        }

        task.resume()
    }

    func buildWeatherPromptModifier(from weatherData: WeatherData?) -> String {
        guard let weatherData = weatherData else {
            return ""
        }

        var modifiers: [String] = []

        if let weatherModifier = weatherData.weatherModifier() {
            modifiers.append("weather: \(weatherModifier)")
        }

        if let tempModifier = weatherData.temperatureModifier() {
            modifiers.append(tempModifier)
        }

        return modifiers.isEmpty ? "" : "Consider the weather context: " + modifiers.joined(separator: ". ") + "."
    }
}
