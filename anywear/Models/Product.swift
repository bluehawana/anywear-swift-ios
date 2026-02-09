//
//  Product.swift
//  anywear
//
//  Data model for products from promotional emails
//

import Foundation

struct Product: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let description: String
    let category: String
    let tags: [String]
    let color: String
    let material: String
    let price: Double?
    let imageUrl: String?
    let productUrl: String?
    let brand: String?
    let occasion: String?
    let nanobananaId: String?

    init(
        name: String,
        description: String = "",
        category: String = "Apparel",
        tags: [String] = [],
        color: String = "",
        material: String = "",
        price: Double? = nil,
        imageUrl: String? = nil,
        productUrl: String? = nil,
        brand: String? = nil,
        occasion: String? = nil,
        nanobananaId: String? = nil
    ) {
        self.name = name
        self.description = description
        self.category = category
        self.tags = tags
        self.color = color
        self.material = material
        self.price = price
        self.imageUrl = imageUrl
        self.productUrl = productUrl
        self.brand = brand
        self.occasion = occasion
        self.nanobananaId = nanobananaId
    }

    var displayName: String {
        if !color.isEmpty {
            return "\(color) \(name)"
        }
        return name
    }

    var priceString: String {
        guard let price = price else { return "" }
        return String(format: "$%.2f", price)
    }

    var categoryIcon: String {
        switch category.lowercased() {
        case "coat", "jacket":
            return "mappin.and.ellipse"
        case "suit":
            return "necktie"
        case "jeans", "pants":
            return "pants"
        case "shirt", "top":
            return "tshirt"
        case "dress":
            return "dress"
        case "shoes":
            return "shoe"
        case "accessory", "accessories":
            return "bag"
        default:
            return "tag"
        }
    }

    var brandDisplayName: String {
        return brand ?? "Unknown Brand"
    }

    var occasionDisplayName: String {
        return occasion ?? "General Wear"
    }

    var hasNanobananaIntegration: Bool {
        return !(nanobananaId?.isEmpty ?? true)
    }
}