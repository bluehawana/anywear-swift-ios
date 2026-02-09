//
//  PromptService.swift
//  anywear
//
//  Service layer for prompt management in the redesigned photo editing platform
//

import Foundation
import UIKit

final class PromptService {
    static let shared = PromptService()

    private let repository = PromptRepository.shared
    private let geminiService = GeminiService.shared

    private init() {}

    // MARK: - Custom Prompts

    func getAllPrompts() -> [Prompt] {
        return repository.getAllPrompts()
    }

    func getPrompts(by category: String) -> [Prompt] {
        return repository.getPrompts(by: category)
    }

    func searchPrompts(query: String) -> [Prompt] {
        return repository.searchPrompts(query: query)
    }

    func getFavoritePrompts() -> [Prompt] {
        return repository.getFavoritePrompts()
    }

    func getPopularPrompts() -> [Prompt] {
        return repository.getPopularPrompts()
    }

    func getRecentPrompts(limit: Int = 20) -> [Prompt] {
        return repository.getRecentPrompts(limit: limit)
    }

    func savePrompt(_ prompt: Prompt) {
        repository.save(prompt)
    }

    func toggleFavorite(_ prompt: Prompt) {
        repository.toggleFavorite(prompt)
    }

    func incrementUsageCount(for prompt: Prompt) {
        repository.incrementUsageCount(for: prompt)
    }

    func createPrompt(
        text: String,
        category: String,
        tags: [String]
    ) -> Prompt {
        let newPrompt = Prompt(
            text: text,
            category: category,
            tags: tags
        )

        repository.save(newPrompt)
        return newPrompt
    }

    // MARK: - Community Prompts

    func getAllCommunityPrompts() -> [CommunityPrompt] {
        return repository.getAllCommunityPrompts()
    }

    func getCommunityPrompts(by category: String) -> [CommunityPrompt] {
        return repository.getCommunityPrompts(by: category)
    }

    func searchCommunityPrompts(query: String) -> [CommunityPrompt] {
        return repository.searchCommunityPrompts(query: query)
    }

    func getPopularCommunityPrompts() -> [CommunityPrompt] {
        return repository.getPopularCommunityPrompts()
    }

    func saveCommunityPrompt(_ prompt: CommunityPrompt) {
        repository.saveCommunityPrompt(prompt)
    }

    func likeCommunityPrompt(_ prompt: CommunityPrompt) {
        repository.likeCommunityPrompt(prompt)
    }

    func addComment(to prompt: inout CommunityPrompt, comment: CommunityPrompt.Comment) {
        prompt.addComment(comment)
        repository.saveCommunityPrompt(prompt)
    }

    func createCommunityPrompt(
        text: String,
        author: String,
        tags: [String],
        category: String
    ) -> CommunityPrompt {
        let newPrompt = CommunityPrompt(
            text: text,
            author: author,
            tags: tags,
            category: category
        )

        repository.saveCommunityPrompt(newPrompt)
        return newPrompt
    }

    // MARK: - Generation

    func generateImage(
        from prompt: String,
        image: UIImage,
        completion: @escaping (Result<UIImage, Error>) -> Void
    ) {
        // Create a mock StyleOption to work with the existing GeminiService
        let mockStyle = StyleOption(
            name: "Custom Prompt",
            description: "Generated from custom prompt",
            hashtags: [],
            prompt: prompt,
            iconName: "text.alignleft",
            color: .blue
        )

        // Create a mock UseCaseOption with standard aspect ratio
        let mockUseCase = UseCaseOption(
            name: "Custom Generation",
            description: "Generated from custom prompt",
            aspectRatio: CGSize(width: 1, height: 1),
            promptModifier: "",
            iconName: "photo.fill"
        )

        geminiService.generateStyledImage(
            originalImage: image,
            style: mockStyle,
            useCase: mockUseCase,
            weatherData: nil
        ) { result in
            // Convert GeminiError to generic Error
            let convertedResult = result.mapError { $0 as Error }
            completion(convertedResult)
        }
    }

    func generateImage(
        from template: Template,
        image: UIImage,
        completion: @escaping (Result<UIImage, Error>) -> Void
    ) {
        TemplateService.shared.applyTemplate(template, to: image, completion: completion)
    }
}