//
//  TemplateService.swift
//  anywear
//
//  Service layer for template management in the redesigned photo editing platform
//

import Foundation
import UIKit

final class TemplateService {
    static let shared = TemplateService()

    private let repository = TemplateRepository.shared
    private let geminiService = GeminiService.shared

    private init() {}

    func getAllTemplates() -> [Template] {
        return repository.getAllTemplates()
    }

    func getTemplates(by category: String) -> [Template] {
        return repository.getTemplates(by: category)
    }

    func getTemplates(by categories: [String]) -> [Template] {
        return repository.getTemplates(by: categories)
    }

    func searchTemplates(query: String) -> [Template] {
        return repository.searchTemplates(query: query)
    }

    func getFeaturedTemplates() -> [Template] {
        return repository.getFeaturedTemplates()
    }

    func getPopularTemplates() -> [Template] {
        return repository.getPopularTemplates()
    }

    func getCategoryNames() -> [String] {
        return Template.Category.allCases.map { $0.rawValue }
    }

    func applyTemplate(
        _ template: Template,
        to image: UIImage,
        completion: @escaping (Result<UIImage, Error>) -> Void
    ) {
        // For now, we'll use the existing Gemini service but with template prompts
        // In a more sophisticated implementation, we might customize this further

        // Create a mock StyleOption to work with the existing GeminiService
        let mockStyle = StyleOption(
            name: template.name,
            description: template.description,
            hashtags: template.tags,
            prompt: template.prompt,
            iconName: template.icon,
            color: .blue // Default color
        )

        // Create a mock UseCaseOption with the template's aspect ratio
        // Use the first available use case as default
        let mockUseCase = UseCaseOption.allCases.first ?? UseCaseOption.allCases[0]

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

    func createCustomTemplate(
        name: String,
        category: String,
        description: String,
        prompt: String,
        tags: [String],
        aspectRatio: CGSize
    ) -> Template {
        let newTemplate = Template(
            name: name,
            category: category,
            description: description,
            prompt: prompt,
            tags: tags,
            aspectRatio: aspectRatio,
            difficultyLevel: .beginner,
            isPremium: false,
            previewImageName: nil,
            createdAt: Date()
        )

        repository.save(newTemplate)
        return newTemplate
    }
}