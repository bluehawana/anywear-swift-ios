//
//  UseCaseOption.swift
//  anywear
//
//  Represents use-case presets for generated images
//

import Foundation
import CoreGraphics

struct UseCaseOption: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let description: String
    let aspectRatio: CGSize
    let promptModifier: String
    let iconName: String

    static let allCases: [UseCaseOption] = [
        UseCaseOption(
            name: "LinkedIn Profile",
            description: "Professional headshot with solid background",
            aspectRatio: CGSize(width: 1, height: 1),
            promptModifier: "professional LinkedIn profile photo, solid dark blue background, confident smile, business attire, upper body portrait",
            iconName: "person.crop.rectangle.fill"
        ),
        UseCaseOption(
            name: "Twitter/X Header",
            description: "Wide format for your profile banner",
            aspectRatio: CGSize(width: 3, height: 1),
            promptModifier: "upper body portrait, wide aspect ratio, suitable for social media profile header, personal branding style",
            iconName: "rectangle.3.group.fill"
        ),
        UseCaseOption(
            name: "Instagram Post",
            description: "Square format, lifestyle vibe",
            aspectRatio: CGSize(width: 1, height: 1),
            promptModifier: "square format, lifestyle photography style, casual confident look, social media ready",
            iconName: "square.fill"
        ),
        UseCaseOption(
            name: "Instagram Story",
            description: "Vertical format, full height",
            aspectRatio: CGSize(width: 9, height: 16),
            promptModifier: "full height portrait, vertical format, modern social media story style, engaging and polished",
            iconName: "rectangle.portrait.fill"
        ),
        UseCaseOption(
            name: "Company ID Photo",
            description: "Formal, uniform background",
            aspectRatio: CGSize(width: 3, height: 4),
            promptModifier: "company ID photo, plain white or grey background, professional formal attire, direct facing camera",
            iconName: "person.crop.square.fill"
        )
    ]

    var aspectRatioString: String {
        "\(Int(aspectRatio.width)):\(Int(aspectRatio.height))"
    }
}
