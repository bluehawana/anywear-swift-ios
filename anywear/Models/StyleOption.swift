//
//  StyleOption.swift
//  anywear
//
//  Represents a fashion style option for the user to choose from
//

import Foundation
import SwiftUI

struct StyleOption: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let description: String
    let hashtags: [String]
    let prompt: String
    let iconName: String
    let color: Color

    static let allStyles: [StyleOption] = [
        StyleOption(
            name: "Black Tie",
            description: "Formal evening wear, tuxedo or elegant dress",
            hashtags: ["#blacktie", "#formal", "#elegant"],
            prompt: "Edit the photo to place the person in an elegant black tie event setting. The person should be wearing a tuxedo or formal evening wear with a bow tie. Background should suggest a sophisticated gala or formal dinner setting.",
            iconName: "sparkles",
            color: .black
        ),
        StyleOption(
            name: "Business Formal",
            description: "Professional attire for corporate environments",
            hashtags: ["#business", "#professional", "#corporate"],
            prompt: "Edit the photo to show the person in business formal attire. Think tailored suits, dress shirts, and polished shoes suitable for important meetings, presentations, or corporate settings. Professional office or conference room background.",
            iconName: "briefcase.fill",
            color: .blue
        ),
        StyleOption(
            name: "Business Casual",
            description: "Smart yet relaxed professional look",
            hashtags: ["#businesscasual", "#smartcasual", "#workwear"],
            prompt: "Edit the photo to show the person in business casual attire. This includes button-down shirts, blazers, dress pants, or smart casual combinations perfect for creative or modern workplaces. Professional but approachable look.",
            iconName: "building.2.fill",
            color: .indigo
        ),
        StyleOption(
            name: "Smart Casual",
            description: "Polished casual style for social occasions",
            hashtags: ["#smartcasual", "#chic", "#sosmart"],
            prompt: "Edit the photo to show the person in smart casual attire. Clean, well-fitted casual clothing with a touch of elegance. Think quality fabrics, subtle accessories, and a put-together look suitable for brunches, gallery openings, or social gatherings.",
            iconName: "paintbrush.fill",
            color: .purple
        ),
        StyleOption(
            name: "Casual",
            description: "Relaxed everyday comfort style",
            hashtags: ["#casual", "#everyday", "#comfort"],
            prompt: "Edit the photo to show the person in casual attire. Comfortable, relaxed clothing suitable for everyday activities. Think jeans, t-shirts, hoodies, or comfortable sweaters in a natural, effortless look.",
            iconName: "house.fill",
            color: .gray
        ),
        StyleOption(
            name: "Athleisure",
            description: "Athletic meets leisurewear fashion",
            hashtags: ["#athleisure", "#fitness", "#activewear"],
            prompt: "Edit the photo to show the person in athleisure wear. Trendy athletic clothing that transitions from gym to street. Think leggings, joggers, hoodies, sneakers, and sporty accessories in a modern, active lifestyle setting.",
            iconName: "figure.run",
            color: .orange
        ),
        StyleOption(
            name: "Streetwear",
            description: "Urban contemporary fashion",
            hashtags: ["#streetwear", "#urban", "#hypebeast"],
            prompt: "Edit the photo to show the person in contemporary streetwear. Urban fashion with trendy pieces, statement items, and street culture influence. Think oversized silhouettes, sneakers, hoodies, and bold accessories in a city setting.",
            iconName: "figure.hiking",
            color: .pink
        ),
        StyleOption(
            name: "Summer Vibes",
            description: "Light and breezy warm weather looks",
            hashtags: ["#summer", "#beach", "#vacation"],
            prompt: "Edit the photo to show the person in summer attire. Light, breathable clothing perfect for warm weather. Think shorts, t-shirts, linen shirts, and casual summer looks in an outdoor setting with warm, sunny lighting.",
            iconName: "sun.max.fill",
            color: .yellow
        ),
        StyleOption(
            name: "Winter",
            description: "Cozy cold weather styling",
            hashtags: ["#winter", "#cozy", "#coldweather"],
            prompt: "Edit the photo to show the person in winter attire. Layered, warm clothing appropriate for cold weather. Think wool coats, scarves, gloves, and thermal layers in a cozy winter setting with appropriate seasonal atmosphere.",
            iconName: "snowflake",
            color: .cyan
        ),
        StyleOption(
            name: "Date Night",
            description: "Romantic evening outfit inspiration",
            hashtags: ["#datenight", "#romantic", "#evening"],
            prompt: "Edit the photo to show the person ready for a romantic date night. Stylish, put-together attire perfect for dinner or evening outings. Think dressy-casual combinations, nice shirts, blazers, or sophisticated casual wear in an intimate, elegant setting.",
            iconName: "heart.fill",
            color: .red
        )
    ]
}
