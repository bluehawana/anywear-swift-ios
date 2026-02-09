//
//  ImageService.swift
//  anywear
//
//  Image processing utilities
//

import Foundation
import UIKit

enum ImageProcessingError: Error, LocalizedError {
    case compressionFailed
    case encodingFailed
    case invalidImage

    var errorDescription: String? {
        switch self {
        case .compressionFailed:
            return "Failed to compress image"
        case .encodingFailed:
            return "Failed to encode image"
        case .invalidImage:
            return "Invalid image format"
        }
    }
}

final class ImageService {
    static let shared = ImageService()

    private init() {}

    func compressImage(_ image: UIImage, quality: CGFloat = 0.8) -> Data? {
        return image.jpegData(compressionQuality: quality)
    }

    func resizeImage(_ image: UIImage, maxDimension: CGFloat = 1024) -> UIImage? {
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

    func encodeImageToBase64(_ image: UIImage) throws -> String {
        guard let data = compressImage(image, quality: 0.7) else {
            throw ImageProcessingError.compressionFailed
        }

        return data.base64EncodedString()
    }

    func decodeBase64ToImage(_ base64String: String) -> UIImage? {
        guard let data = Data(base64Encoded: base64String) else {
            return nil
        }

        return UIImage(data: data)
    }

    func imageFromData(_ data: Data) -> UIImage? {
        return UIImage(data: data)
    }

    func dataFromImage(_ image: UIImage, format: ImageFormat = .jpeg(quality: 0.8)) -> Data? {
        switch format {
        case .jpeg(let quality):
            return image.jpegData(compressionQuality: quality)
        case .png:
            return image.pngData()
        }
    }

    enum ImageFormat {
        case jpeg(quality: CGFloat)
        case png
    }

    func prepareImageForAPI(_ image: UIImage) -> (data: Data, base64: String)? {
        let resized = resizeImage(image, maxDimension: 1024)
        guard let resized = resized,
              let data = compressImage(resized, quality: 0.7),
              let base64 = try? encodeImageToBase64(resized) else {
            return nil
        }

        return (data, base64)
    }
}
