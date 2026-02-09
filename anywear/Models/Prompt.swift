//
//  Prompt.swift
//  anywear
//
//  Data model for custom prompts in the redesigned photo editing platform
//

import Foundation

struct Prompt: Identifiable, Codable, Hashable {
    let id = UUID()
    let text: String
    let category: String
    let tags: [String]
    let createdAt: Date
    var isFavorite: Bool
    var usageCount: Int
    let author: String?

    init(
        text: String,
        category: String = "General",
        tags: [String] = [],
        createdAt: Date = Date(),
        isFavorite: Bool = false,
        usageCount: Int = 0,
        author: String? = nil
    ) {
        self.text = text
        self.category = category
        self.tags = tags
        self.createdAt = createdAt
        self.isFavorite = isFavorite
        self.usageCount = usageCount
        self.author = author
    }

    enum Category: String, CaseIterable {
        case general = "General"
        case portrait = "Portrait"
        case landscape = "Landscape"
        case fashion = "Fashion"
        case social = "Social Media"
        case product = "Product"
        case artistic = "Artistic"
        case fun = "Fun & Creative"

        var icon: String {
            switch self {
            case .general: return "text.alignleft"
            case .portrait: return "person.fill"
            case .landscape: return "mountain.fill"
            case .fashion: return "tshirt.fill"
            case .social: return "person.2.fill"
            case .product: return "cart.fill"
            case .artistic: return "paintbrush.fill"
            case .fun: return "gamecontroller.fill"
            }
        }
    }

    var categoryName: String {
        Category(rawValue: category)?.rawValue ?? category
    }

    var icon: String {
        Category(rawValue: category)?.icon ?? "text.alignleft"
    }
}