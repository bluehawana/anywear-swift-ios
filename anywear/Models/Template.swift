//
//  Template.swift
//  anywear
//
//  Data model for templates in the redesigned photo editing platform
//

import Foundation
import CoreGraphics

struct Template: Identifiable, Codable, Hashable {
    let id = UUID()
    let name: String
    let category: String
    let description: String
    let prompt: String
    let tags: [String]
    let aspectRatio: CGSize
    let difficultyLevel: DifficultyLevel
    let isPremium: Bool
    let previewImageName: String?
    let createdAt: Date

    enum DifficultyLevel: String, Codable {
        case beginner
        case intermediate
        case advanced
    }

    enum Category: String, CaseIterable {
        case fashion = "Fashion & Style"
        case social = "Social Media"
        case business = "Business & Marketing"
        case creative = "Creative & Artistic"
        case fun = "Fun & Entertainment"
        case products = "Product Visualization"

        var icon: String {
            switch self {
            case .fashion: return "tshirt.fill"
            case .social: return "person.2.fill"
            case .business: return "briefcase.fill"
            case .creative: return "paintbrush.fill"
            case .fun: return "gamecontroller.fill"
            case .products: return "cart.fill"
            }
        }
    }

    var categoryName: String {
        Category(rawValue: category)?.rawValue ?? category
    }

    var icon: String {
        Category(rawValue: category)?.icon ?? "photo.fill"
    }
}


