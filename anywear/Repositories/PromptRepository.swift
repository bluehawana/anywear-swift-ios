//
//  PromptRepository.swift
//  anywear
//
//  Repository for managing prompt data in the redesigned photo editing platform
//

import Foundation

final class PromptRepository {
    static let shared = PromptRepository()

    private var prompts: [Prompt] = []
    private var communityPrompts: [CommunityPrompt] = []

    private init() {
        loadSamplePrompts()
        loadSampleCommunityPrompts()
    }

    func getAllPrompts() -> [Prompt] {
        return prompts
    }

    func getPrompts(by category: String) -> [Prompt] {
        return prompts.filter { $0.category == category }
    }

    func searchPrompts(query: String) -> [Prompt] {
        let lowercasedQuery = query.lowercased()
        return prompts.filter {
            $0.text.lowercased().contains(lowercasedQuery) ||
            $0.tags.contains(where: { $0.lowercased().contains(lowercasedQuery) })
        }
    }

    func getFavoritePrompts() -> [Prompt] {
        return prompts.filter { $0.isFavorite }
    }

    func getPopularPrompts() -> [Prompt] {
        return prompts.sorted { $0.usageCount > $1.usageCount }.prefix(10).map { $0 }
    }

    func getRecentPrompts(limit: Int = 20) -> [Prompt] {
        return prompts.sorted { $0.createdAt > $1.createdAt }.prefix(limit).map { $0 }
    }

    func save(_ prompt: Prompt) {
        if let index = prompts.firstIndex(where: { $0.id == prompt.id }) {
            prompts[index] = prompt
        } else {
            prompts.append(prompt)
        }
    }

    func toggleFavorite(_ prompt: Prompt) {
        if let index = prompts.firstIndex(where: { $0.id == prompt.id }) {
            var updatedPrompt = prompts[index]
            updatedPrompt.isFavorite.toggle()
            prompts[index] = updatedPrompt
        }
    }

    func incrementUsageCount(for prompt: Prompt) {
        if let index = prompts.firstIndex(where: { $0.id == prompt.id }) {
            var updatedPrompt = prompts[index]
            updatedPrompt.usageCount += 1
            prompts[index] = updatedPrompt
        }
    }

    // MARK: - Community Prompts

    func getAllCommunityPrompts() -> [CommunityPrompt] {
        return communityPrompts
    }

    func getCommunityPrompts(by category: String) -> [CommunityPrompt] {
        return communityPrompts.filter { $0.category == category }
    }

    func searchCommunityPrompts(query: String) -> [CommunityPrompt] {
        let lowercasedQuery = query.lowercased()
        return communityPrompts.filter {
            $0.text.lowercased().contains(lowercasedQuery) ||
            $0.tags.contains(where: { $0.lowercased().contains(lowercasedQuery) }) ||
            $0.author.lowercased().contains(lowercasedQuery)
        }
    }

    func getPopularCommunityPrompts() -> [CommunityPrompt] {
        return communityPrompts.sorted { $0.likes > $1.likes }.prefix(10).map { $0 }
    }

    func saveCommunityPrompt(_ prompt: CommunityPrompt) {
        if let index = communityPrompts.firstIndex(where: { $0.id == prompt.id }) {
            communityPrompts[index] = prompt
        } else {
            communityPrompts.append(prompt)
        }
    }

    func likeCommunityPrompt(_ prompt: CommunityPrompt) {
        if let index = communityPrompts.firstIndex(where: { $0.id == prompt.id }) {
            var updatedPrompt = communityPrompts[index]
            updatedPrompt.likes += 1
            communityPrompts[index] = updatedPrompt
        }
    }

    private func loadSamplePrompts() {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"

        let samplePrompts = [
            Prompt(
                text: "A professional headshot with a clean white background, business attire, and confident expression",
                category: "Portrait",
                tags: ["professional", "headshot", "business", "white background"],
                createdAt: dateFormatter.date(from: "2026-01-15") ?? Date(),
                isFavorite: true,
                usageCount: 42
            ),

            Prompt(
                text: "A cinematic portrait with dramatic lighting, shadows, and a moody atmosphere",
                category: "Portrait",
                tags: ["cinematic", "dramatic", "moody", "portrait"],
                createdAt: dateFormatter.date(from: "2026-01-10") ?? Date(),
                isFavorite: false,
                usageCount: 28
            ),

            Prompt(
                text: "A vibrant landscape photo with saturated colors and dramatic sky during golden hour",
                category: "Landscape",
                tags: ["landscape", "golden hour", "vibrant", "nature"],
                createdAt: dateFormatter.date(from: "2026-01-05") ?? Date(),
                isFavorite: true,
                usageCount: 35
            ),

            Prompt(
                text: "A fashion editorial style photo with avant-garde styling and high-fashion aesthetic",
                category: "Fashion",
                tags: ["fashion", "editorial", "avant-garde", "high-fashion"],
                createdAt: dateFormatter.date(from: "2026-01-20") ?? Date(),
                isFavorite: false,
                usageCount: 19
            ),

            Prompt(
                text: "A product shot of clothing items arranged aesthetically on a clean surface",
                category: "Product",
                tags: ["product", "clothing", "still life", "commercial"],
                createdAt: dateFormatter.date(from: "2026-01-25") ?? Date(),
                isFavorite: true,
                usageCount: 51
            ),

            // Prompts based on gpt4o-image-prompts repository style
            Prompt(
                text: "A surreal dreamscape where floating islands drift through clouds, with waterfalls cascading into the sky, illuminated by bioluminescent plants in twilight hues",
                category: "Artistic",
                tags: ["surreal", "dreamscape", "fantasy", "bioluminescent"],
                createdAt: dateFormatter.date(from: "2026-01-30") ?? Date(),
                isFavorite: false,
                usageCount: 15
            ),

            Prompt(
                text: "Cyberpunk cityscape at night with neon signs reflecting on wet streets, flying vehicles穿梭其间, and people in futuristic attire",
                category: "Artistic",
                tags: ["cyberpunk", "cityscape", "neon", "future"],
                createdAt: dateFormatter.date(from: "2026-02-01") ?? Date(),
                isFavorite: true,
                usageCount: 23
            )
        ]

        prompts = samplePrompts
    }

    private func loadSampleCommunityPrompts() {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"

        let sampleCommunityPrompts = [
            CommunityPrompt(
                text: "Steampunk explorer in Victorian attire with brass goggles and mechanical accessories, standing in front of an airship",
                author: "CreativeUser123",
                likes: 124,
                comments: [
                    CommunityPrompt.Comment(author: "PhotoEnthusiast", text: "This turned out amazing! Love the attention to detail.", createdAt: Date()),
                    CommunityPrompt.Comment(author: "AIWizard", text: "Great prompt! Got fantastic results with minor adjustments.", createdAt: Date())
                ],
                createdAt: dateFormatter.date(from: "2026-01-18") ?? Date(),
                tags: ["steampunk", "victorian", "explorer", "fantasy"],
                category: "Artistic"
            ),

            CommunityPrompt(
                text: "Person wearing the latest winter collection jacket from a promotional email, in a snowy mountain setting with professional outdoor gear",
                author: "FashionForward",
                likes: 89,
                comments: [
                    CommunityPrompt.Comment(author: "StyleGuru", text: "Perfect for visualizing products from emails!", createdAt: Date())
                ],
                createdAt: dateFormatter.date(from: "2026-02-03") ?? Date(),
                tags: ["fashion", "winter", "product", "outdoor"],
                category: "Product"
            ),

            CommunityPrompt(
                text: "Cozy cabin interior during a snowstorm with warm lighting, person wearing comfy sweater from email promotion, hot cocoa nearby",
                author: "HomeDecorator",
                likes: 156,
                comments: [
                    CommunityPrompt.Comment(author: "InteriorFan", text: "This is exactly what I wanted to visualize from that email!", createdAt: Date()),
                    CommunityPrompt.Comment(author: "CozyLife", text: "Beautiful atmospheric prompt. Got wonderful results.", createdAt: Date())
                ],
                createdAt: dateFormatter.date(from: "2026-01-22") ?? Date(),
                tags: ["cozy", "cabin", "winter", "home"],
                category: "Landscape"
            )
        ]

        communityPrompts = sampleCommunityPrompts
    }
}