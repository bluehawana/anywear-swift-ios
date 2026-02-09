//
//  Vacation.swift
//  anywear
//
//  Data models for vacation planning and styling recommendations
//

import Foundation

struct VacationPlan: Identifiable, Codable {
    let id = UUID()
    let destination: Location
    let startDate: Date
    let endDate: Date
    let purpose: VacationPurpose
    let activities: [ActivityType]
    let accommodationType: AccommodationType
    let preferredStyle: StylePreference

    var durationInDays: Int {
        Calendar.current.dateComponents([.day], from: startDate, to: endDate).day ?? 0
    }
}

enum VacationPurpose: String, CaseIterable, Codable {
    case leisure = "Leisure"
    case business = "Business"
    case adventure = "Adventure"
    case cultural = "Cultural"
    case beach = "Beach"
    case ski = "Ski"
    case cityTour = "City Tour"

    var description: String {
        switch self {
        case .leisure:
            return "Relaxation and enjoyment"
        case .business:
            return "Work meetings and conferences"
        case .adventure:
            return "Outdoor activities and exploration"
        case .cultural:
            return "Historical sites and museums"
        case .beach:
            return "Sun, sand, and swimming"
        case .ski:
            return "Winter sports and snow activities"
        case .cityTour:
            return "Urban exploration and sightseeing"
        }
    }

    var icon: String {
        switch self {
        case .leisure:
            return "figure.walk"
        case .business:
            return "briefcase"
        case .adventure:
            return "mountain.2"
        case .cultural:
            return "building.columns"
        case .beach:
            return "umbrella.beach"
        case .ski:
            return "sportscourt"
        case .cityTour:
            return "building.2"
        }
    }
}

enum ActivityType: String, CaseIterable, Codable {
    case swimming = "Swimming"
    case hiking = "Hiking"
    case dining = "Fine Dining"
    case sightseeing = "Sightseeing"
    case shopping = "Shopping"
    case nightlife = "Nightlife"
    case sports = "Sports"
    case relaxation = "Relaxation"
    case photography = "Photography"
    case meetings = "Meetings"

    var description: String {
        switch self {
        case .swimming:
            return "Beach or pool activities"
        case .hiking:
            return "Outdoor trails and nature walks"
        case .dining:
            return "Restaurants and culinary experiences"
        case .sightseeing:
            return "Tours and landmark visits"
        case .shopping:
            return "Retail therapy and markets"
        case .nightlife:
            return "Bars, clubs, and evening entertainment"
        case .sports:
            return "Active games and fitness"
        case .relaxation:
            return "Spa treatments and downtime"
        case .photography:
            return "Scenic spots and memorable moments"
        case .meetings:
            return "Professional gatherings and networking"
        }
    }

    var icon: String {
        switch self {
        case .swimming:
            return "figure.pool.swim"
        case .hiking:
            return "figure.hiking"
        case .dining:
            return "fork.knife"
        case .sightseeing:
            return "location"
        case .shopping:
            return "cart"
        case .nightlife:
            return "moon"
        case .sports:
            return "figure.run"
        case .relaxation:
            return "leaf"
        case .photography:
            return "camera"
        case .meetings:
            return "person.2"
        }
    }
}

enum AccommodationType: String, CaseIterable, Codable {
    case hotel = "Hotel"
    case hostel = "Hostel"
    case vacationRental = "Vacation Rental"
    case resort = "Resort"
    case camping = "Camping"
    case luxury = "Luxury Accommodation"

    var description: String {
        switch self {
        case .hotel:
            return "Standard hotel room"
        case .hostel:
            return "Budget-friendly shared accommodation"
        case .vacationRental:
            return "Apartment or house rental"
        case .resort:
            return "All-inclusive resort facilities"
        case .camping:
            return "Outdoor camping experience"
        case .luxury:
            return "High-end luxury accommodations"
        }
    }
}

enum StylePreference: String, CaseIterable, Codable {
    case classic = "Classic"
    case casual = "Casual"
    case formal = "Formal"
    case bohemian = "Bohemian"
    case minimalist = "Minimalist"
    case streetwear = "Streetwear"
    case vintage = "Vintage"
    case athletic = "Athletic"

    var description: String {
        switch self {
        case .classic:
            return "Timeless and elegant"
        case .casual:
            return "Comfortable and relaxed"
        case .formal:
            return "Professional and polished"
        case .bohemian:
            return "Free-spirited and artistic"
        case .minimalist:
            return "Simple and clean-lined"
        case .streetwear:
            return "Urban and trendy"
        case .vintage:
            return "Retro-inspired and unique"
        case .athletic:
            return "Sporty and functional"
        }
    }

    var icon: String {
        switch self {
        case .classic:
            return "crown"
        case .casual:
            return "tshirt"
        case .formal:
            return "necktie"
        case .bohemian:
            return "sparkles"
        case .minimalist:
            return "square"
        case .streetwear:
            return "person.fill"
        case .vintage:
            return "clock"
        case .athletic:
            return "figure.run"
        }
    }
}

struct OutfitRecommendation: Identifiable, Codable {
    let id = UUID()
    let name: String
    let description: String
    let clothingItems: [ClothingItem]
    let occasions: [ActivityType]
    let weatherSuitability: String
    let style: StylePreference
}

struct ClothingItem: Identifiable, Codable, Hashable {
    let id = UUID()
    let name: String
    let category: ClothingCategory
    let brand: String?
    let description: String
    let suitableWeather: [String]  // e.g., ["warm", "hot", "cool"]
    let suitableActivities: [ActivityType]
    let priceRange: PriceRange?
    let imageUrl: String?
}

enum ClothingCategory: String, CaseIterable, Codable {
    case tops = "Tops"
    case bottoms = "Bottoms"
    case dresses = "Dresses"
    case outerwear = "Outerwear"
    case footwear = "Footwear"
    case accessories = "Accessories"
    case swimwear = "Swimwear"
    case activewear = "Activewear"
    case formalWear = "Formal Wear"

    var description: String {
        switch self {
        case .tops:
            return "Shirts, blouses, t-shirts"
        case .bottoms:
            return "Pants, skirts, shorts"
        case .dresses:
            return "One-piece garments"
        case .outerwear:
            return "Jackets, coats, sweaters"
        case .footwear:
            return "Shoes, boots, sandals"
        case .accessories:
            return "Hats, bags, jewelry, scarves"
        case .swimwear:
            return "Bathing suits, cover-ups"
        case .activewear:
            return "Sports and workout clothing"
        case .formalWear:
            return "Suits, evening wear, business attire"
        }
    }
}

enum PriceRange: String, CaseIterable, Codable {
    case budget = "Budget ($)"
    case midRange = "Mid-range ($$)"
    case premium = "Premium ($$$)"
    case luxury = "Luxury ($$$$)"

    var description: String {
        switch self {
        case .budget:
            return "Affordable options"
        case .midRange:
            return "Moderate pricing"
        case .premium:
            return "Higher-end quality"
        case .luxury:
            return "Luxury brand pricing"
        }
    }
}