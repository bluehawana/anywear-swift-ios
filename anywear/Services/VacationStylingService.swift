//
//  VacationStylingService.swift
//  anywear
//
//  Service for generating vacation styling recommendations based on destination, weather, and preferences
//

import Foundation
import UIKit

enum VacationStylingError: Error, LocalizedError {
    case invalidDestination
    case weatherDataUnavailable
    case noRecommendationsFound
    case generationFailed(String)

    var errorDescription: String? {
        switch self {
        case .invalidDestination:
            return "Invalid destination selected"
        case .weatherDataUnavailable:
            return "Unable to fetch weather data for the selected dates"
        case .noRecommendationsFound:
            return "No styling recommendations found for your criteria"
        case .generationFailed(let message):
            return "Failed to generate recommendations: \(message)"
        }
    }
}

final class VacationStylingService {
    static let shared = VacationStylingService()

    private let weatherService = WeatherService.shared
    private let geminiService = GeminiService.shared

    private init() {}

    func generateVacationRecommendations(
        for vacationPlan: VacationPlan,
        userPhoto: UIImage,
        completion: @escaping (Result<[OutfitRecommendation], VacationStylingError>) -> Void
    ) {
        // First, get weather data for the destination
        fetchWeatherForVacation(vacationPlan: vacationPlan) { [weak self] result in
            switch result {
            case .success(let weatherData):
                // Generate outfit recommendations based on weather and vacation details
                let recommendations = self?.generateOutfitRecommendations(
                    for: vacationPlan,
                    weatherData: weatherData
                ) ?? []

                DispatchQueue.main.async {
                    completion(.success(recommendations))
                }

            case .failure(let error):
                DispatchQueue.main.async {
                    completion(.failure(.weatherDataUnavailable))
                }
            }
        }
    }

    private func fetchWeatherForVacation(
        vacationPlan: VacationPlan,
        completion: @escaping (Result<WeatherData?, WeatherError>) -> Void
    ) {
        // For simplicity, we'll fetch weather for the first day of the trip
        // In a more sophisticated implementation, we could fetch data for the entire duration
        weatherService.fetchWeather(
            latitude: vacationPlan.destination.latitude,
            longitude: vacationPlan.destination.longitude,
            date: vacationPlan.startDate,
            completion: completion
        )
    }

    private func generateOutfitRecommendations(
        for vacationPlan: VacationPlan,
        weatherData: WeatherData?
    ) -> [OutfitRecommendation] {
        var recommendations: [OutfitRecommendation] = []

        // Determine predominant weather conditions
        let weatherConditions = determineWeatherConditions(from: weatherData)

        // Generate recommendations for each day/activity based on purpose
        let activities = vacationPlan.activities.isEmpty ? [.relaxation] : vacationPlan.activities

        for (index, activity) in activities.enumerated() {
            let recommendation = createOutfitRecommendation(
                for: activity,
                purpose: vacationPlan.purpose,
                weatherConditions: weatherConditions,
                stylePreference: vacationPlan.preferredStyle,
                dayNumber: index + 1
            )
            recommendations.append(recommendation)
        }

        // Add a "packed suitcase" recommendation with versatile items
        let packedRecommendation = createPackedRecommendation(
            activities: activities,
            weatherConditions: weatherConditions,
            stylePreference: vacationPlan.preferredStyle
        )
        recommendations.append(packedRecommendation)

        return recommendations
    }

    private func determineWeatherConditions(from weatherData: WeatherData?) -> [String] {
        guard let weatherData = weatherData else { return ["moderate"] }

        var conditions: [String] = []

        if let tempModifier = weatherData.temperatureModifier() {
            // Extract temperature descriptor from the modifier string
            if tempModifier.contains("very cold") {
                conditions.append("cold")
            } else if tempModifier.contains("cool") {
                conditions.append("cool")
            } else if tempModifier.contains("mild") {
                conditions.append("mild")
            } else if tempModifier.contains("warm") {
                conditions.append("warm")
            } else if tempModifier.contains("hot") {
                conditions.append("hot")
            }
        }

        if let weatherModifier = weatherData.weatherModifier() {
            if weatherModifier.contains("rain") {
                conditions.append("rainy")
            } else if weatherModifier.contains("snow") {
                conditions.append("snowy")
            } else if weatherModifier.contains("sunny") {
                conditions.append("sunny")
            } else if weatherModifier.contains("cloudy") {
                conditions.append("cloudy")
            }
        }

        return conditions.isEmpty ? ["moderate"] : conditions
    }

    private func createOutfitRecommendation(
        for activity: ActivityType,
        purpose: VacationPurpose,
        weatherConditions: [String],
        stylePreference: StylePreference,
        dayNumber: Int
    ) -> OutfitRecommendation {
        let name = "\(activity.rawValue) Outfit - Day \(dayNumber)"
        let description = generateOutfitDescription(
            for: activity,
            purpose: purpose,
            weatherConditions: weatherConditions,
            stylePreference: stylePreference
        )

        let clothingItems = generateClothingItems(
            for: activity,
            weatherConditions: weatherConditions,
            stylePreference: stylePreference
        )

        let weatherSuitability = weatherConditions.joined(separator: ", ")

        return OutfitRecommendation(
            name: name,
            description: description,
            clothingItems: clothingItems,
            occasions: [activity],
            weatherSuitability: weatherSuitability,
            style: stylePreference
        )
    }

    private func createPackedRecommendation(
        activities: [ActivityType],
        weatherConditions: [String],
        stylePreference: StylePreference
    ) -> OutfitRecommendation {
        let name = "Packed Suitcase Essentials"
        let description = "Versatile pieces that work for multiple occasions during your trip"

        // Generate a mix of items suitable for all planned activities
        var allItems: [ClothingItem] = []

        // Add basics for each weather condition
        for condition in weatherConditions {
            let basics = generateBasicsForWeather(condition: condition, style: stylePreference)
            allItems.append(contentsOf: basics)
        }

        // Add items for each activity type
        for activity in activities {
            let activityItems = generateItemsForActivity(activity: activity, style: stylePreference)
            allItems.append(contentsOf: activityItems)
        }

        // Remove duplicates while preserving order
        var uniqueItems: [ClothingItem] = []
        var seenIds: Set<UUID> = []

        for item in allItems {
            if !seenIds.contains(item.id) {
                uniqueItems.append(item)
                seenIds.insert(item.id)
            }
        }

        return OutfitRecommendation(
            name: name,
            description: description,
            clothingItems: uniqueItems,
            occasions: activities,
            weatherSuitability: weatherConditions.joined(separator: ", "),
            style: stylePreference
        )
    }

    private func generateOutfitDescription(
        for activity: ActivityType,
        purpose: VacationPurpose,
        weatherConditions: [String],
        stylePreference: StylePreference
    ) -> String {
        var description = "Perfect for \(activity.description.lowercased())"

        if !weatherConditions.isEmpty {
            description += " in \(weatherConditions.joined(separator: ", ")) weather"
        }

        description += " with a \(stylePreference.rawValue.lowercased()) aesthetic."

        switch activity {
        case .swimming:
            description += " Pack your swimwear and a quick-dry cover-up."
        case .hiking:
            description += " Comfortable, breathable layers are essential."
        case .dining:
            description += " Smart casual attire that's appropriate for restaurants."
        case .sightseeing:
            description += " Practical clothing that's comfortable for walking."
        case .shopping:
            description += " Stylish yet practical pieces for retail therapy."
        case .nightlife:
            description += " Something that transitions from day to night."
        case .sports:
            description += " Athletic wear that supports your active lifestyle."
        case .relaxation:
            description += " Comfortable loungewear for downtime."
        case .photography:
            description += " Picture-perfect outfits for memorable shots."
        case .meetings:
            description += " Professional attire suitable for business settings."
        }

        return description
    }

    private func generateClothingItems(
        for activity: ActivityType,
        weatherConditions: [String],
        stylePreference: StylePreference
    ) -> [ClothingItem] {
        switch activity {
        case .swimming:
            return [
                ClothingItem(
                    name: "Swim Trunks",
                    category: .swimwear,
                    brand: nil,
                    description: "Quick-drying swim trunks perfect for beach or pool",
                    suitableWeather: ["warm", "hot"],
                    suitableActivities: [.swimming],
                    priceRange: .midRange,
                    imageUrl: nil
                ),
                ClothingItem(
                    name: "Cover-Up Shirt",
                    category: .tops,
                    brand: nil,
                    description: "Lightweight shirt to wear over swimwear",
                    suitableWeather: ["warm", "hot"],
                    suitableActivities: [.swimming, .sightseeing],
                    priceRange: .midRange,
                    imageUrl: nil
                )
            ]

        case .hiking:
            return [
                ClothingItem(
                    name: "Moisture-Wicking Shirt",
                    category: .tops,
                    brand: nil,
                    description: "Breathable athletic shirt for outdoor activities",
                    suitableWeather: ["cool", "mild", "warm"],
                    suitableActivities: [.hiking, .sports],
                    priceRange: .midRange,
                    imageUrl: nil
                ),
                ClothingItem(
                    name: "Hiking Pants",
                    category: .bottoms,
                    brand: nil,
                    description: "Comfortable, flexible pants for trail walking",
                    suitableWeather: ["cool", "mild", "warm"],
                    suitableActivities: [.hiking],
                    priceRange: .midRange,
                    imageUrl: nil
                )
            ]

        default:
            // Generic items based on weather and style preference
            var items: [ClothingItem] = []

            for condition in weatherConditions {
                items.append(contentsOf: generateBasicsForWeather(condition: condition, style: stylePreference))
            }

            return items
        }
    }

    private func generateBasicsForWeather(condition: String, style: StylePreference) -> [ClothingItem] {
        switch condition {
        case "cold":
            return [
                ClothingItem(
                    name: "Warm Jacket",
                    category: .outerwear,
                    brand: nil,
                    description: "Insulated winter jacket for cold temperatures",
                    suitableWeather: ["cold"],
                    suitableActivities: [.sightseeing, .shopping, .dining],
                    priceRange: .premium,
                    imageUrl: nil
                ),
                ClothingItem(
                    name: "Thermal Base Layer",
                    category: .tops,
                    brand: nil,
                    description: "Underneath layer to keep you warm",
                    suitableWeather: ["cold"],
                    suitableActivities: [.sightseeing, .hiking],
                    priceRange: .midRange,
                    imageUrl: nil
                )
            ]

        case "cool":
            return [
                ClothingItem(
                    name: "Light Jacket",
                    category: .outerwear,
                    brand: nil,
                    description: "Versatile jacket for cool weather",
                    suitableWeather: ["cool"],
                    suitableActivities: [.sightseeing, .shopping, .dining],
                    priceRange: .midRange,
                    imageUrl: nil
                )
            ]

        case "warm", "hot":
            return [
                ClothingItem(
                    name: "Lightweight Shirt",
                    category: .tops,
                    brand: nil,
                    description: "Breathable fabric for warm weather",
                    suitableWeather: ["warm", "hot"],
                    suitableActivities: [.sightseeing, .shopping, .dining],
                    priceRange: .midRange,
                    imageUrl: nil
                ),
                ClothingItem(
                    name: "Shorts or Lightweight Pants",
                    category: .bottoms,
                    brand: nil,
                    description: "Cool and comfortable bottom for hot weather",
                    suitableWeather: ["warm", "hot"],
                    suitableActivities: [.sightseeing, .shopping, .relaxation],
                    priceRange: .midRange,
                    imageUrl: nil
                )
            ]

        default:
            return [
                ClothingItem(
                    name: "Versatile T-Shirt",
                    category: .tops,
                    brand: nil,
                    description: "Everyday basic suitable for most activities",
                    suitableWeather: ["mild", "moderate"],
                    suitableActivities: [.sightseeing, .shopping, .relaxation],
                    priceRange: .budget,
                    imageUrl: nil
                )
            ]
        }
    }

    private func generateItemsForActivity(activity: ActivityType, style: StylePreference) -> [ClothingItem] {
        switch activity {
        case .dining:
            return [
                ClothingItem(
                    name: "Smart Casual Shirt",
                    category: .tops,
                    brand: nil,
                    description: "Polished yet relaxed for restaurant settings",
                    suitableWeather: ["mild", "warm", "cool"],
                    suitableActivities: [.dining, .nightlife],
                    priceRange: .midRange,
                    imageUrl: nil
                )
            ]

        case .nightlife:
            return [
                ClothingItem(
                    name: "Stylish Top",
                    category: .tops,
                    brand: nil,
                    description: "Something that makes you feel confident for evening outings",
                    suitableWeather: ["mild", "warm"],
                    suitableActivities: [.nightlife, .dining],
                    priceRange: .midRange,
                    imageUrl: nil
                )
            ]

        default:
            return []
        }
    }
}