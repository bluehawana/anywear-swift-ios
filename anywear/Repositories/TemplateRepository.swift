//
//  TemplateRepository.swift
//  anywear
//
//  Repository for managing template data in the redesigned photo editing platform
//

import Foundation

final class TemplateRepository {
    static let shared = TemplateRepository()

    private var templates: [Template] = []

    private init() {
        loadSampleTemplates()
    }

    func getAllTemplates() -> [Template] {
        return templates
    }

    func getTemplates(by category: String) -> [Template] {
        return templates.filter { $0.category == category }
    }

    func getTemplates(by categories: [String]) -> [Template] {
        return templates.filter { categories.contains($0.category) }
    }

    func searchTemplates(query: String) -> [Template] {
        let lowercasedQuery = query.lowercased()
        return templates.filter {
            $0.name.lowercased().contains(lowercasedQuery) ||
            $0.description.lowercased().contains(lowercasedQuery) ||
            $0.tags.contains(where: { $0.lowercased().contains(lowercasedQuery) })
        }
    }

    func getFeaturedTemplates() -> [Template] {
        // For now, return the first 6 templates as featured
        return Array(templates.prefix(6))
    }

    func getPopularTemplates() -> [Template] {
        // For now, return templates sorted by a mock popularity metric
        return templates.sorted { $0.createdAt > $1.createdAt }.prefix(10).map { $0 }
    }

    func save(_ template: Template) {
        if let index = templates.firstIndex(where: { $0.id == template.id }) {
            templates[index] = template
        } else {
            templates.append(template)
        }
    }

    func delete(_ template: Template) {
        templates.removeAll { $0.id == template.id }
    }

    private func loadSampleTemplates() {
        // Load sample templates for demonstration
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"

        let sampleTemplates = [
            // Fashion & Style Templates
            Template(
                name: "Professional Headshot",
                category: "Fashion & Style",
                description: "Create a polished professional headshot perfect for LinkedIn or corporate profiles",
                prompt: "Edit the photo to create a professional headshot with a clean, neutral background. The person should be wearing business attire with a confident, approachable expression. Soft, even lighting that highlights facial features without harsh shadows.",
                tags: ["portrait", "professional", "headshot", "business"],
                aspectRatio: CGSize(width: 1, height: 1),
                difficultyLevel: .beginner,
                isPremium: false,
                previewImageName: nil,
                createdAt: dateFormatter.date(from: "2026-01-15") ?? Date()
            ),

            Template(
                name: "Evening Glamour",
                category: "Fashion & Style",
                description: "Transform your look into elegant evening wear with dramatic lighting",
                prompt: "Edit the photo to place the person in an elegant evening setting. They should be wearing sophisticated formal attire with glamorous accessories. Dramatic lighting with soft highlights and deep shadows to create a cinematic effect. Rich, luxurious background.",
                tags: ["glamour", "evening", "formal", "cinematic"],
                aspectRatio: CGSize(width: 3, height: 4),
                difficultyLevel: .intermediate,
                isPremium: true,
                previewImageName: nil,
                createdAt: dateFormatter.date(from: "2026-01-20") ?? Date()
            ),

            // Social Media Templates
            Template(
                name: "Instagram Story",
                category: "Social Media",
                description: "Vertical format optimized for Instagram Stories with engaging design",
                prompt: "Edit the photo for Instagram Story format with vibrant colors and dynamic composition. Vertical orientation with space for text overlays. Modern, energetic aesthetic perfect for social sharing. Add subtle visual effects for engagement.",
                tags: ["instagram", "story", "social", "vertical"],
                aspectRatio: CGSize(width: 9, height: 16),
                difficultyLevel: .beginner,
                isPremium: false,
                previewImageName: nil,
                createdAt: dateFormatter.date(from: "2026-01-10") ?? Date()
            ),

            Template(
                name: "Twitter Header",
                category: "Social Media",
                description: "Wide format profile banner optimized for Twitter/X",
                prompt: "Edit the photo for Twitter/X header format with landscape orientation. The person should be positioned to leave space for profile information. Professional yet personable look that represents personal brand. Clean, modern aesthetic.",
                tags: ["twitter", "header", "banner", "profile"],
                aspectRatio: CGSize(width: 3, height: 1),
                difficultyLevel: .beginner,
                isPremium: false,
                previewImageName: nil,
                createdAt: dateFormatter.date(from: "2026-01-12") ?? Date()
            ),

            // Business & Marketing Templates
            Template(
                name: "Corporate Presentation",
                category: "Business & Marketing",
                description: "Professional look for business presentations and company materials",
                prompt: "Edit the photo to create a corporate presentation style image. The person should be wearing business professional attire with a confident, knowledgeable expression. Clean background that suggests a professional environment like an office or conference room.",
                tags: ["business", "corporate", "presentation", "professional"],
                aspectRatio: CGSize(width: 4, height: 3),
                difficultyLevel: .intermediate,
                isPremium: true,
                previewImageName: nil,
                createdAt: dateFormatter.date(from: "2026-01-18") ?? Date()
            ),

            // Product Visualization Templates
            Template(
                name: "Winter Coat Try-On",
                category: "Product Visualization",
                description: "Visualize yourself wearing stylish winter coats from promotional emails",
                prompt: "Edit the photo to show the person wearing a stylish winter coat or down jacket. The coat should look realistic and well-fitted. Winter background with snow or cityscape. Professional outdoor lighting that showcases the coat's features and texture.",
                tags: ["coat", "jacket", "winter", "fashion", "product"],
                aspectRatio: CGSize(width: 3, height: 4),
                difficultyLevel: .intermediate,
                isPremium: false,
                previewImageName: nil,
                createdAt: dateFormatter.date(from: "2026-02-01") ?? Date()
            ),

            Template(
                name: "Leisure Suit Showcase",
                category: "Product Visualization",
                description: "Try on casual leisure suits and coordinated outfits",
                prompt: "Edit the photo to show the person wearing a coordinated leisure suit or casual outfit. Relaxed, comfortable clothing perfect for weekend activities. Natural, lifestyle setting that suggests休闲时光. Bright, inviting lighting.",
                tags: ["suit", "leisure", "casual", "outfit", "product"],
                aspectRatio: CGSize(width: 3, height: 4),
                difficultyLevel: .beginner,
                isPremium: false,
                previewImageName: nil,
                createdAt: dateFormatter.date(from: "2026-02-02") ?? Date()
            ),

            Template(
                name: "Denim Collection",
                category: "Product Visualization",
                description: "Showcase different jeans and denim products from promotional emails",
                prompt: "Edit the photo to show the person wearing stylish denim jeans or a denim outfit. Various denim washes and styles. Casual, urban setting that complements denim fashion. Natural daylight that shows fabric texture and color accurately.",
                tags: ["jeans", "denim", "casual", "fashion", "product"],
                aspectRatio: CGSize(width: 3, height: 4),
                difficultyLevel: .beginner,
                isPremium: false,
                previewImageName: nil,
                createdAt: dateFormatter.date(from: "2026-02-03") ?? Date()
            )
        ]

        templates = sampleTemplates
    }
}