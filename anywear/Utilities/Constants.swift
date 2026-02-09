//
//  Constants.swift
//  anywear
//
//  App-wide constants
//

import Foundation

enum Constants {
    enum API {
        static let geminiBaseURL = "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash-image-preview:generateContent"
        static let openMeteoBaseURL = "https://api.open-meteo.com/v1/forecast"
    }

    enum UI {
        static let cornerRadius: CGFloat = 16
        static let smallCornerRadius: CGFloat = 8
        static let padding: CGFloat = 16
        static let smallPadding: CGFloat = 8
        static let iconSize: CGFloat = 24
        static let largeIconSize: CGFloat = 48
    }

    enum Image {
        static let maxDimension: CGFloat = 1024
        static let compressionQuality: CGFloat = 0.8
        static let thumbnailSize: CGFloat = 200
    }

    enum Animation {
        static let defaultDuration: Double = 0.3
        static let springDuration: Double = 0.5
    }

    enum Storage {
        static let maxHistoryCount = 50
    }
}
