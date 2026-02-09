//
//  PhotoViewModel.swift
//  anywear
//
//  Manages photo capture and image generation flow
//

import Foundation
import SwiftUI
import UIKit
import Combine
import AVFoundation
import Photos

enum PhotoSource {
    case camera
    case library
}

enum GenerationState: Equatable {
    case idle
    case loading
    case generating(progress: Double)
    case success(UIImage)
    case failure(String)

    static func == (lhs: GenerationState, rhs: GenerationState) -> Bool {
        switch (lhs, rhs) {
        case (.idle, .idle):
            return true
        case (.loading, .loading):
            return true
        case (.generating(let a), .generating(let b)):
            return a == b
        case (.success(let a), .success(let b)):
            return a.pngData() == b.pngData()
        case (.failure(let a), .failure(let b)):
            return a == b
        default:
            return false
        }
    }
}

final class PhotoViewModel: ObservableObject {
    @Published var capturedPhoto: UserPhoto?
    @Published var generationState: GenerationState = .idle
    @Published var currentResult: GenerationResult?
    @Published var history: [GenerationResult] = []

    @Published var hasCameraPermission: Bool = false
    @Published var hasPhotoLibraryPermission: Bool = false

    private let geminiService = GeminiService.shared
    private let imageService = ImageService.shared

    func checkPermissions() {
        checkCameraPermission()
        checkPhotoLibraryPermission()
    }

    private func checkCameraPermission() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            hasCameraPermission = true
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                DispatchQueue.main.async {
                    self?.hasCameraPermission = granted
                }
            }
        default:
            hasCameraPermission = false
        }
    }

    private func checkPhotoLibraryPermission() {
        switch PHPhotoLibrary.authorizationStatus(for: .readWrite) {
        case .authorized, .limited:
            hasPhotoLibraryPermission = true
        case .notDetermined:
            PHPhotoLibrary.requestAuthorization(for: .readWrite) { [weak self] status in
                DispatchQueue.main.async {
                    self?.hasPhotoLibraryPermission = status == .authorized || status == .limited
                }
            }
        default:
            hasPhotoLibraryPermission = false
        }
    }

    func setPhoto(_ image: UIImage, source: PhotoSource) {
        let photo = UserPhoto(
            image: image,
            capturedAt: Date(),
            sourceType: source == .camera ? .camera : .library
        )
        capturedPhoto = photo
    }

    func generateStyledImage(
        style: StyleOption,
        useCase: UseCaseOption,
        weatherData: WeatherData?
    ) {
        guard let photo = capturedPhoto else {
            generationState = .failure("No photo selected")
            return
        }

        generationState = .loading

        geminiService.generateStyledImage(
            originalImage: photo.image,
            style: style,
            useCase: useCase,
            weatherData: weatherData
        ) { [weak self] result in
            guard let self = self else { return }

            switch result {
            case .success(let styledImage):
                let result = GenerationResult(
                    originalPhoto: photo,
                    styledImage: styledImage,
                    style: style,
                    useCase: useCase,
                    weatherData: weatherData,
                    createdAt: Date()
                )
                self.currentResult = result
                self.history.insert(result, at: 0)
                self.generationState = .success(styledImage)

            case .failure(let error):
                self.generationState = .failure(error.localizedDescription)
            }
        }
    }

    func saveToPhotoLibrary(_ image: UIImage, completion: @escaping (Bool) -> Void) {
        PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
            guard status == .authorized || status == .limited else {
                DispatchQueue.main.async {
                    completion(false)
                }
                return
            }

            PHPhotoLibrary.shared().performChanges {
                PHAssetChangeRequest.creationRequestForAsset(from: image)
            } completionHandler: { success, error in
                DispatchQueue.main.async {
                    completion(success)
                }
            }
        }
    }

    func shareImage(_ image: UIImage, from viewController: UIViewController) {
        let activityVC = UIActivityViewController(
            activityItems: [image],
            applicationActivities: nil
        )

        if let popover = activityVC.popoverPresentationController {
            popover.sourceView = viewController.view
            popover.sourceRect = CGRect(
                x: viewController.view.bounds.midX,
                y: viewController.view.bounds.midY,
                width: 0,
                height: 0
            )
        }

        viewController.present(activityVC, animated: true)
    }

    func reset() {
        capturedPhoto = nil
        generationState = .idle
        currentResult = nil
    }

    func clearHistory() {
        history.removeAll()
    }
}
