//
//  UserPhoto.swift
//  anywear
//
//  Represents a user photo with metadata
//

import Foundation
import UIKit

struct UserPhoto: Identifiable, Hashable {
    let id = UUID()
    let image: UIImage
    let capturedAt: Date
    let sourceType: SourceType

    enum SourceType: String, Codable {
        case camera
        case library
    }

    var jpegData: Data? {
        image.jpegData(compressionQuality: 0.8)
    }

    var base64String: String? {
        guard let data = jpegData else { return nil }
        return data.base64EncodedString()
    }

    func resizedImage(maxDimension: CGFloat = 1024) -> UIImage? {
        let size = image.size

        guard size.width > maxDimension || size.height > maxDimension else {
            return image
        }

        let scale: CGFloat
        if size.width > size.height {
            scale = maxDimension / size.width
        } else {
            scale = maxDimension / size.height
        }

        let newSize = CGSize(width: size.width * scale, height: size.height * scale)

        let renderer = UIGraphicsImageRenderer(size: newSize)
        return renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: newSize))
        }
    }
}

struct GenerationResult: Identifiable {
    let id = UUID()
    let originalPhoto: UserPhoto
    let styledImage: UIImage?
    let style: StyleOption
    let useCase: UseCaseOption
    let weatherData: WeatherData?
    let createdAt: Date
}
