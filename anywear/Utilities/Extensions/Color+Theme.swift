//
//  Color+Theme.swift
//  anywear
//
//  Theme colors and color extensions
//

import SwiftUI

extension Color {
    static let styloPrimary = Color(
        red: 0.459,
        green: 0.318,
        blue: 0.831
    )

    static let styloSecondary = Color(
        red: 0.875,
        green: 0.318,
        blue: 0.529
    )

    static let styloBackground = Color(.systemBackground)
    static let styloSecondaryBackground = Color(.secondarySystemBackground)
    static let styloTertiaryBackground = Color(.tertiarySystemBackground)

    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }

    func toHex() -> String? {
        guard let components = UIColor(self).cgColor.components else { return nil }

        let r = components[0]
        let g = components.count > 1 ? components[1] : r
        let b = components.count > 2 ? components[2] : r

        return String(format: "#%02X%02X%02X",
                      Int(r * 255),
                      Int(g * 255),
                      Int(b * 255))
    }
}

extension LinearGradient {
    static let styloGradient = LinearGradient(
        colors: [.styloPrimary, .styloSecondary],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let sunriseGradient = LinearGradient(
        colors: [.orange, .pink, .purple],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let coolGradient = LinearGradient(
        colors: [.blue, .cyan, .teal],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}
