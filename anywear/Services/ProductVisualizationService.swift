//
//  ProductVisualizationService.swift
//  anywear
//
//  Service for visualizing products from promotional emails
//

import Foundation
import UIKit

// Add nanobanana service import if available
#if canImport(anywear.Services.NanobananaService)
import class anywear.Services.NanobananaService
#endif
import class anywear.Utilities.KeychainManager

final class ProductVisualizationService {
    static let shared = ProductVisualizationService()

    private let geminiService = GeminiService.shared

    private init() {}

    func visualizeProduct(
        product: Product,
        on personImage: UIImage,
        completion: @escaping (Result<UIImage, Error>) -> Void
    ) {
        // Check if nanobanana API key is available and try to use enhanced visualization
        #if canImport(anywear.Services.NanobananaService)
        if KeychainManager.shared.hasNanobananaAPIKey() {
            // Try to extract product ID from URL for nanobanana API
            if let productId = extractProductId(from: product.productUrl ?? "") {
                NanobananaService.shared.visualizeProduct(
                    productId: productId,
                    personImage: personImage,
                    occasion: product.occasion ?? "professional"
                ) { result in
                    switch result {
                    case .success(let enhancedImage):
                        // Use nanobanana's enhanced visualization
                        completion(.success(enhancedImage))
                        return
                    case .failure(let error):
                        print("Nanobanana visualization failed: \(error.localizedDescription)")
                        // Fall back to Gemini service
                        break
                    }
                }
            }
        }
        #endif

        // Create a specialized prompt for product visualization
        let prompt = createProductVisualizationPrompt(for: product)

        // Create a mock StyleOption to work with the existing GeminiService
        let mockStyle = StyleOption(
            name: product.name,
            description: "Visualize \(product.name) from \(product.brand ?? "retailer")",
            hashtags: product.tags,
            prompt: prompt,
            iconName: "cart.fill",
            color: .blue
        )

        // Use occasion-specific use case if available
        let useCase: UseCaseOption
        if let occasion = product.occasion?.lowercased() {
            switch occasion {
            case "interview", "job interview", "professional":
                // Find business/professional use case or fall back to default
                useCase = UseCaseOption.allCases.first { $0.name.lowercased().contains("professional") } ??
                         UseCaseOption.allCases.first { $0.name.lowercased().contains("business") } ??
                         UseCaseOption.allCases[0]
            case "casual", "everyday":
                useCase = UseCaseOption.allCases.first { $0.name.lowercased().contains("casual") } ??
                         UseCaseOption.allCases[0]
            default:
                useCase = UseCaseOption.allCases[0]
            }
        } else {
            useCase = UseCaseOption.allCases[0]
        }

        geminiService.generateStyledImage(
            originalImage: personImage,
            style: mockStyle,
            useCase: useCase,
            weatherData: nil
        ) { result in
            // Convert GeminiError to generic Error
            let convertedResult = result.mapError { $0 as Error }
            completion(convertedResult)
        }
    }

    private func createProductVisualizationPrompt(for product: Product) -> String {
        var prompt = "Edit the photo to show the person wearing the \(product.name). "

        // Add product-specific details
        if !product.description.isEmpty {
            prompt += "\(product.description) "
        }

        // Adjust context based on occasion
        let occasionContext: String
        if let occasion = product.occasion?.lowercased() {
            switch occasion {
            case "interview", "job interview", "professional":
                occasionContext = "in a professional business setting suitable for a job interview. The styling should be conservative and appropriate for a corporate environment. Clean, well-fitted attire that conveys confidence and professionalism."
            case "casual", "everyday":
                occasionContext = "in a casual, everyday setting. Relaxed styling that's appropriate for daily wear with natural lighting that shows comfort and approachability."
            case "party", "evening", "nightlife":
                occasionContext = "in an evening or party setting. Stylish and fashionable presentation with appropriate lighting to highlight the garment's special features and appeal."
            case "outdoor", "sports", "active":
                occasionContext = "in an active outdoor setting. Functional and comfortable styling that demonstrates the garment's performance qualities and suitability for physical activities."
            default:
                occasionContext = "in an appropriate setting that showcases the product's features for \(occasion) occasions."
            }
        } else {
            // Add category-specific context
            switch product.category.lowercased() {
            case "coat", "jacket", "downcoat":
                occasionContext = "in a setting that showcases the garment's features. Professional outerwear styling with appropriate background and lighting that highlights the fabric texture and design details."
            case "suit", "leisure suit":
                occasionContext = "in a lifestyle setting that complements the garment's style. Casual-professional balance with natural lighting that showcases the fit and fabric quality."
            case "jeans", "pants":
                occasionContext = "in a casual setting that demonstrates the fit and style. Natural, everyday environment with lighting that shows the denim wash and texture clearly."
            case "shirt", "top":
                occasionContext = "in a setting appropriate for the garment's style. Proper lighting that highlights the fabric, color, and design details."
            default:
                occasionContext = "in an appropriate setting that showcases the product's features. Professional styling with proper lighting to highlight the item's qualities."
            }
        }

        prompt += "The person should be wearing the \(product.name) \(occasionContext) "

        // Add brand-specific context if available
        if let brand = product.brand, !brand.isEmpty {
            prompt += "Represent the \(brand) brand quality and style appropriately. "
        }

        // Add material specifics if available
        if !product.material.isEmpty {
            prompt += "Pay special attention to the \(product.material) material and how it drapes or fits on the person. "
        }

        // Add color specifics if available
        if !product.color.isEmpty {
            prompt += "The \(product.color) color should be accurately represented and complement the overall styling. "
        }

        prompt += "Maintain the person's face and identity while realistically placing the product on them. High quality, professional result with attention to realistic fabric rendering and natural posing."

        return prompt
    }

    func createProductFromEmailContent(subject: String, body: String) -> Product {
        // Parse email content to extract product information
        // This is a simplified implementation - in practice, you'd want more sophisticated parsing

        let productName = extractProductName(from: subject, body: body)
        let productDescription = extractProductDescription(from: body)
        let productCategory = extractProductCategory(from: subject, body: body)
        let productTags = extractProductTags(from: subject, body: body)
        let productColor = extractProductColor(from: body)
        let productMaterial = extractProductMaterial(from: body)

        return Product(
            name: productName,
            description: productDescription,
            category: productCategory,
            tags: productTags,
            color: productColor,
            material: productMaterial,
            price: extractProductPrice(from: body),
            imageUrl: nil
        )
    }

    func createProductFromUrl(_ url: String) -> Product {
        // Parse URL to extract product information from fashion retailers like GANT
        let productName = extractProductName(from: url)
        let productBrand = extractBrand(from: url)
        let productCategory = extractProductCategory(from: url)
        let productColor = extractProductColor(from: url)
        let productId = extractProductId(from: url)

        // Default values that could be enhanced with actual web scraping or API calls
        let productTags = extractProductTags(from: productName, body: productBrand)
        let material = extractProductMaterial(from: productName)

        return Product(
            name: productName,
            description: "Stylish \(productName) from \(productBrand)",
            category: productCategory,
            tags: productTags,
            color: productColor,
            material: material,
            price: nil, // Could be populated from web scraping or API
            imageUrl: nil, // Could be populated from web scraping or API
            productUrl: url,
            brand: productBrand,
            occasion: "professional", // Default to professional, could be customized
            nanobananaId: productId
        )
    }

    private func extractProductName(from subject: String, body: String) -> String {
        // Look for product names in subject and body
        let content = subject + " " + body

        // Simple keyword-based extraction (would be more sophisticated in practice)
        if content.lowercased().contains("downcoat") || content.lowercased().contains("winter coat") {
            return "Winter Downcoat"
        } else if content.lowercased().contains("leisure suit") {
            return "Leisure Suit"
        } else if content.lowercased().contains("jeans") {
            return "Designer Jeans"
        } else {
            return "Featured Product"
        }
    }

    private func extractProductDescription(from body: String) -> String {
        // Extract key selling points from email body
        // This is simplified - real implementation would be more robust
        return "Stylish and comfortable apparel from our latest collection"
    }

    private func extractProductCategory(from subject: String, body: String) -> String {
        let content = subject + " " + body

        if content.lowercased().contains("coat") || content.lowercased().contains("jacket") {
            return "Coat"
        } else if content.lowercased().contains("suit") {
            return "Suit"
        } else if content.lowercased().contains("jeans") || content.lowercased().contains("pants") {
            return "Jeans"
        } else if content.lowercased().contains("shirt") || content.lowercased().contains("top") {
            return "Shirt"
        } else {
            return "Apparel"
        }
    }

    private func extractProductTags(from subject: String, body: String) -> [String] {
        let content = (subject + " " + body).lowercased()
        var tags: [String] = []

        // Extract common tags based on content
        if content.contains("winter") || content.contains("cold") {
            tags.append("winter")
        }
        if content.contains("sale") || content.contains("discount") {
            tags.append("sale")
        }
        if content.contains("new") || content.contains("collection") {
            tags.append("new")
        }
        if content.contains("limited") {
            tags.append("limited")
        }

        return tags
    }

    private func extractProductColor(from body: String) -> String {
        // Simple color extraction - would be more sophisticated in practice
        let colorKeywords = ["black", "white", "blue", "red", "green", "yellow", "purple", "pink", "orange", "brown", "grey", "navy"]

        for color in colorKeywords {
            if body.lowercased().contains(color) {
                return color.capitalized
            }
        }

        return ""
    }

    private func extractProductMaterial(from body: String) -> String {
        // Simple material extraction - would be more sophisticated in practice
        let materialKeywords = ["cotton", "wool", "polyester", "denim", "silk", "linen", "cashmere", "leather"]

        for material in materialKeywords {
            if body.lowercased().contains(material) {
                return material.capitalized
            }
        }

        return ""
    }

    private func extractProductPrice(from body: String) -> Double? {
        // Simple price extraction - would be more sophisticated in practice
        let regex = try? NSRegularExpression(pattern: "\\$([0-9]+(?:\\.[0-9]{2})?)")
        if let match = regex?.firstMatch(in: body, range: NSRange(body.startIndex..., in: body)) {
            let priceString = String(body[Range(match.range(at: 1), in: body)!])
            return Double(priceString)
        }

        return nil
    }

    private func extractProductId(from url: String) -> String? {
        // Extract product ID from URL
        // Example: https://www.gant.se/shield-sweatshirt-med-rund-hals-black/4201414-5.html
        // Should return "4201414-5"

        // Look for pattern of digits followed by optional hyphen and digits before .html
        let pattern = "[0-9]+(?:-[0-9]+)*\\.html"
        let regex = try? NSRegularExpression(pattern: pattern, options: [])

        if let match = regex?.firstMatch(in: url, range: NSRange(url.startIndex..., in: url)),
           let range = Range(match.range, in: url) {
            let matchString = String(url[range])
            // Remove .html extension
            return matchString.replacingOccurrences(of: ".html", with: "")
        }

        // Alternative: get last path component
        if let urlObj = URL(string: url),
           let lastComponent = urlObj.lastPathComponent.components(separatedBy: ".").first,
           !lastComponent.isEmpty && lastComponent != "/" {
            return lastComponent
        }

        return nil
    }

    // MARK: - URL Parsing Methods

    private func extractProductName(from url: String) -> String {
        // Parse product name from URL
        // Example: https://www.gant.se/shield-sweatshirt-med-rund-hals-black/4201414-5.html
        // Should return "Shield Sweatshirt Med Rund Hals Black"

        // Extract the slug between the last / and .html or last /
        if let lastSlashRange = url.range(of: "/", options: .backwards),
           let htmlRange = url.range(of: ".html", options: .backwards) {
            let productSlug = String(url[lastSlashRange.upperBound..<htmlRange.lowerBound])
            // Convert hyphens to spaces and capitalize
            let productName = productSlug.replacingOccurrences(of: "-", with: " ")
                .split(separator: " ")
                .map { $0.capitalized }
                .joined(separator: " ")
            return productName.isEmpty ? "Featured Product" : productName
        } else if let lastSlashRange = url.range(of: "/", options: .backwards) {
            // If no .html, get everything after last slash
            let productSlug = String(url[url.index(after: lastSlashRange.upperBound)...])
            let productName = productSlug.replacingOccurrences(of: "-", with: " ")
                .split(separator: " ")
                .map { $0.capitalized }
                .joined(separator: " ")
            return productName.isEmpty ? "Featured Product" : productName
        }

        return "Featured Product"
    }

    private func extractBrand(from url: String) -> String {
        // Extract brand from URL domain
        // Example: https://www.gant.se/... -> "GANT"

        if url.contains("gant") {
            return "GANT"
        } else if url.contains("uniqlo") {
            return "UNIQLO"
        } else if url.contains("tommy") {
            return "Tommy Hilfiger"
        } else if url.contains("ralphlauren") || url.contains("ralph-lauren") {
            return "Ralph Lauren"
        } else if url.contains("hennes") || url.contains("hm.com") {
            return "H&M"
        } else {
            // Extract from domain
            if let urlObj = URL(string: url),
               let host = urlObj.host {
                // Remove www. and .com/.se/etc.
                let cleanHost = host.replacingOccurrences(of: "www.", with: "")
                if let domainEnd = cleanHost.range(of: ".") {
                    return String(cleanHost[..<domainEnd.lowerBound]).capitalized
                }
                return cleanHost.capitalized
            }
        }
        return "Unknown Brand"
    }

    private func extractProductCategory(from url: String) -> String {
        // Infer category from URL or product name
        let lowercasedUrl = url.lowercased()

        if lowercasedUrl.contains("sweatshirt") || lowercasedUrl.contains("hoodie") {
            return "Shirt"
        } else if lowercasedUrl.contains("jacket") || lowercasedUrl.contains("coat") {
            return "Jacket"
        } else if lowercasedUrl.contains("pants") || lowercasedUrl.contains("jeans") {
            return "Pants"
        } else if lowercasedUrl.contains("shirt") {
            return "Shirt"
        } else if lowercasedUrl.contains("dress") {
            return "Dress"
        } else if lowercasedUrl.contains("shoe") || lowercasedUrl.contains("sneaker") {
            return "Shoes"
        } else if lowercasedUrl.contains("suit") {
            return "Suit"
        } else {
            return "Apparel"
        }
    }

    private func extractProductColor(from url: String) -> String {
        // Extract color from URL if available
        let lowercasedUrl = url.lowercased()

        // Common color keywords
        let colorKeywords = ["black", "white", "blue", "red", "green", "yellow", "purple", "pink", "orange", "brown", "grey", "navy", "beige", "khaki"]

        for color in colorKeywords {
            if lowercasedUrl.contains(color) {
                return color.capitalized
            }
        }

        return ""
    }
}