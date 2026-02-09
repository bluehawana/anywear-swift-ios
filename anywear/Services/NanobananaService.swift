//
//  NanobananaService.swift
//  anywear
//
//  Service for integrating with nanobanana's fashion API and token system
//

import Foundation
import UIKit

// Assuming nanobanana has some kind of token or API system
struct NanobananaConfig {
    static let baseUrl = "https://api.nanobanana.com/v1"

    static var apiKey: String {
        return KeychainManager.shared.getNanobananaAPIKey() ?? ""
    }
}

enum NanobananaError: Error, LocalizedError {
    case noApiKey
    case invalidResponse
    case networkError(Error)
    case decodingError(Error)
    case rateLimited
    case unauthorized

    var errorDescription: String? {
        switch self {
        case .noApiKey:
            return "nanobanana API key not configured"
        case .invalidResponse:
            return "Invalid response from nanobanana API"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .decodingError(let error):
            return "Failed to process response: \(error.localizedDescription)"
        case .rateLimited:
            return "Rate limited by nanobanana API"
        case .unauthorized:
            return "Unauthorized access to nanobanana API"
        }
    }
}

// Response models for nanobanana API
struct NanobananaProductResponse: Codable {
    let id: String
    let name: String
    let description: String
    let brand: String
    let category: String
    let price: Double?
    let currency: String?
    let imageUrl: String?
    let colors: [String]?
    let sizes: [String]?
    let materials: [String]?
    let occasions: [String]?
    let ratings: NanobananaRatings?

    struct NanobananaRatings: Codable {
        let average: Double
        let count: Int
    }
}

struct NanobananaStylingAdvice: Codable {
    let productId: String
    let occasion: String
    let advice: String
    let搭配建议: String //搭配建议 means "styling advice" in Chinese
    let recommendedColors: [String]?
    let recommendedSizes: [String]?
}

final class NanobananaService {
    static let shared = NanobananaService()

    private let session = URLSession.shared

    private init() {}

    /// Get detailed product information from nanobanana API
    func getProductDetails(
        productId: String,
        completion: @escaping (Result<NanobananaProductResponse, NanobananaError>) -> Void
    ) {
        guard !NanobananaConfig.apiKey.isEmpty else {
            completion(.failure(.noApiKey))
            return
        }

        guard let url = URL(string: "\(NanobananaConfig.baseUrl)/products/\(productId)") else {
            completion(.failure(.invalidResponse))
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("Bearer \(NanobananaConfig.apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        let task = session.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(.networkError(error)))
                return
            }

            guard let data = data else {
                completion(.failure(.invalidResponse))
                return
            }

            do {
                let product = try JSONDecoder().decode(NanobananaProductResponse.self, from: data)
                completion(.success(product))
            } catch {
                completion(.failure(.decodingError(error)))
            }
        }

        task.resume()
    }

    /// Get styling advice for a product and specific occasion
    func getStylingAdvice(
        productId: String,
        occasion: String,
        completion: @escaping (Result<NanobananaStylingAdvice, NanobananaError>) -> Void
    ) {
        guard !NanobananaConfig.apiKey.isEmpty else {
            completion(.failure(.noApiKey))
            return
        }

        guard let url = URL(string: "\(NanobananaConfig.baseUrl)/styling-advice") else {
            completion(.failure(.invalidResponse))
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(NanobananaConfig.apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let requestBody = [
            "productId": productId,
            "occasion": occasion
        ]

        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        } catch {
            completion(.failure(.decodingError(error)))
            return
        }

        let task = session.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(.networkError(error)))
                return
            }

            guard let data = data else {
                completion(.failure(.invalidResponse))
                return
            }

            do {
                let advice = try JSONDecoder().decode(NanobananaStylingAdvice.self, from: data)
                completion(.success(advice))
            } catch {
                completion(.failure(.decodingError(error)))
            }
        }

        task.resume()
    }

    /// Enhanced product visualization using nanobanana's AI
    func visualizeProduct(
        productId: String,
        personImage: UIImage,
        occasion: String,
        completion: @escaping (Result<UIImage, NanobananaError>) -> Void
    ) {
        guard !NanobananaConfig.apiKey.isEmpty else {
            completion(.failure(.noApiKey))
            return
        }

        guard let url = URL(string: "\(NanobananaConfig.baseUrl)/visualize") else {
            completion(.failure(.invalidResponse))
            return
        }

        // Convert image to base64
        guard let imageData = personImage.jpegData(compressionQuality: 0.8),
              let base64Image = imageData.base64EncodedString().addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) else {
            completion(.failure(.invalidResponse))
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(NanobananaConfig.apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let requestBody = [
            "productId": productId,
            "personImage": "data:image/jpeg;base64,\(base64Image)",
            "occasion": occasion
        ]

        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        } catch {
            completion(.failure(.decodingError(error)))
            return
        }

        let task = session.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(.networkError(error)))
                return
            }

            guard let data = data,
                  let image = UIImage(data: data) else {
                completion(.failure(.invalidResponse))
                return
            }

            completion(.success(image))
        }

        task.resume()
    }
}