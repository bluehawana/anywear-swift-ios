//
//  GeminiService.swift
//  anywear
//
//  Google Gemini API integration for AI image generation
//

import Foundation
import UIKit

enum GeminiError: Error, LocalizedError {
    case noAPIKey
    case invalidResponse
    case networkError(Error)
    case decodingError(Error)
    case generationFailed(String)
    case rateLimited
    case unauthorized
    case encodingFailed

    var errorDescription: String? {
        switch self {
        case .noAPIKey:
            return "API key not configured. Please add your Google Gemini API key in settings."
        case .invalidResponse:
            return "Invalid response from server"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .decodingError(let error):
            return "Failed to process response: \(error.localizedDescription)"
        case .generationFailed(let message):
            return "Generation failed: \(message)"
        case .rateLimited:
            return "Too many requests. Please wait a moment and try again."
        case .unauthorized:
            return "Invalid API key. Please check your settings."
        case .encodingFailed:
            return "Failed to encode image"
        }
    }
}

struct GeminiRequest: Codable {
    let contents: [Content]

    struct Content: Codable {
        let parts: [Part]
    }

    struct Part: Codable {
        let text: String?
        let inlineData: InlineData?
    }

    struct InlineData: Codable {
        let mimeType: String
        let data: String
    }
}

struct GeminiResponse: Codable {
    let candidates: [Candidate]?
    let error: GeminiAPIError?

    struct Candidate: Codable {
        let content: Content
        let finishReason: String?
        let safetyRatings: [SafetyRating]?

        enum CodingKeys: String, CodingKey {
            case content
            case finishReason = "finish_reason"
            case safetyRatings = "safety_ratings"
        }
    }

    struct Content: Codable {
        let parts: [Part]
    }

    struct Part: Codable {
        let text: String?
        let inlineData: InlineData?
    }

    struct InlineData: Codable {
        let mimeType: String
        let data: String
    }

    struct SafetyRating: Codable {
        let category: String
        let probability: String
    }

    struct GeminiAPIError: Codable {
        let code: Int
        let message: String
        let status: String
    }
}

final class GeminiService {
    static let shared = GeminiService()

    private let baseURL = "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash-image-preview:generateContent"
    private let session = URLSession.shared
    private let imageService = ImageService.shared

    private var apiKey: String? {
        KeychainManager.shared.getAPIKey()
    }

    private init() {}

    func setAPIKey(_ key: String) throws {
        try KeychainManager.shared.saveAPIKey(key)
    }

    func generateStyledImage(
        originalImage: UIImage,
        style: StyleOption,
        useCase: UseCaseOption,
        weatherData: WeatherData?,
        completion: @escaping (Result<UIImage, GeminiError>) -> Void
    ) {
        guard let apiKey = apiKey else {
            completion(.failure(.noAPIKey))
            return
        }

        guard let base64Image = try? imageService.encodeImageToBase64(originalImage) else {
            completion(.failure(.encodingFailed))
            return
        }

        let weatherModifier = WeatherService.shared.buildWeatherPromptModifier(from: weatherData)

        let enhancedPrompt = buildEnhancedPrompt(
            style: style,
            useCase: useCase,
            weatherModifier: weatherModifier
        )

        let request = GeminiRequest(contents: [
            GeminiRequest.Content(parts: [
                GeminiRequest.Part(text: nil, inlineData: GeminiRequest.InlineData(
                    mimeType: "image/jpeg",
                    data: base64Image
                )),
                GeminiRequest.Part(text: enhancedPrompt, inlineData: nil)
            ])
        ])

        sendRequest(apiKey: apiKey, request: request, completion: completion)
    }

    private func buildEnhancedPrompt(style: StyleOption, useCase: UseCaseOption, weatherModifier: String) -> String {
        var prompt = style.prompt

        prompt += " " + useCase.promptModifier

        if !weatherModifier.isEmpty {
            prompt += " " + weatherModifier
        }

        prompt += " Maintain the person's face and identity while transforming their outfit and setting. High quality, professional result."

        return prompt
    }

    private func sendRequest(
        apiKey: String,
        request: GeminiRequest,
        completion: @escaping (Result<UIImage, GeminiError>) -> Void
    ) {
        var urlComponents = URLComponents(string: baseURL)
        urlComponents?.queryItems = [URLQueryItem(name: "key", value: apiKey)]

        guard let url = urlComponents?.url else {
            completion(.failure(.invalidResponse))
            return
        }

        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let encoder = JSONEncoder()
        guard let httpBody = try? encoder.encode(request) else {
            completion(.failure(.invalidResponse))
            return
        }

        urlRequest.httpBody = httpBody

        let task = session.dataTask(with: urlRequest) { data, response, error in
            if let error = error {
                completion(.failure(.networkError(error)))
                return
            }

            guard let httpResponse = response as? HTTPURLResponse else {
                completion(.failure(.invalidResponse))
                return
            }

            switch httpResponse.statusCode {
            case 401:
                completion(.failure(.unauthorized))
                return
            case 429:
                completion(.failure(.rateLimited))
                return
            default:
                break
            }

            guard let data = data else {
                completion(.failure(.invalidResponse))
                return
            }

            do {
                let decoder = JSONDecoder()
                let geminiResponse = try decoder.decode(GeminiResponse.self, from: data)

                if let error = geminiResponse.error {
                    completion(.failure(.generationFailed(error.message)))
                    return
                }

                guard let candidate = geminiResponse.candidates?.first,
                      let part = candidate.content.parts.first(where: { $0.inlineData != nil }),
                      let inlineData = part.inlineData,
                      let imageData = Data(base64Encoded: inlineData.data),
                      let image = UIImage(data: imageData) else {
                    completion(.failure(.invalidResponse))
                    return
                }

                completion(.success(image))
            } catch {
                completion(.failure(.decodingError(error)))
            }
        }

        task.resume()
    }
}
