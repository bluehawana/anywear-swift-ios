//
//  VacationResultsView.swift
//  anywear
//
//  View for displaying vacation styling recommendations
//

import SwiftUI

struct VacationResultsView: View {
    let recommendations: [OutfitRecommendation]
    @ObservedObject var photoViewModel: PhotoViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    headerSection

                    ForEach(recommendations) { recommendation in
                        RecommendationCard(recommendation: recommendation)
                    }
                }
                .padding()
            }
            .navigationTitle("Your Recommendations")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Back") {
                        dismiss()
                    }
                }
            }
        }
    }

    private var headerSection: some View {
        VStack(spacing: 16) {
            Image(systemName: "wand.and.stars")
                .font(.largeTitle)
                .foregroundColor(.accentColor)

            Text("Personalized Recommendations")
                .font(.title2)
                .fontWeight(.bold)

            Text("Here are outfit suggestions tailored to your trip")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.bottom)
    }
}

struct RecommendationCard: View {
    let recommendation: OutfitRecommendation

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: recommendation.style.icon)
                    .font(.title3)
                    .foregroundColor(.accentColor)

                VStack(alignment: .leading, spacing: 2) {
                    Text(recommendation.name)
                        .font(.headline)

                    Text(recommendation.style.rawValue)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Spacer()
            }

            Text(recommendation.description)
                .font(.subheadline)
                .foregroundColor(.primary)

            // Weather suitability
            HStack {
                Image(systemName: "thermometer")
                    .font(.caption)
                    .foregroundColor(.secondary)

                Text("Suitable for: \(recommendation.weatherSuitability)")
                    .font(.caption)
                    .foregroundColor(.secondary)

                Spacer()
            }

            // Activities
            if !recommendation.occasions.isEmpty {
                HStack {
                    Image(systemName: "figure.walk")
                        .font(.caption)
                        .foregroundColor(.secondary)

                    Text("Perfect for: \(recommendation.occasions.map { $0.rawValue }.joined(separator: ", "))")
                        .font(.caption)
                        .foregroundColor(.secondary)

                    Spacer()
                }
            }

            // Clothing items
            VStack(alignment: .leading, spacing: 8) {
                Text("Items included:")
                    .font(.subheadline)
                    .fontWeight(.semibold)

                ForEach(Array(recommendation.clothingItems.prefix(3)), id: \.id) { item in
                    HStack {
                        Image(systemName: getItemIcon(for: item.category))
                            .font(.caption)
                            .foregroundColor(.accentColor)

                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.name)
                                .font(.subheadline)

                            Text(item.category.rawValue)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }

                        Spacer()
                    }
                    .padding(.vertical, 4)
                }

                if recommendation.clothingItems.count > 3 {
                    Text("+ \(recommendation.clothingItems.count - 3) more items")
                        .font(.caption)
                        .foregroundColor(.accentColor)
                }
            }
            .padding()
            .background(Color(.secondarySystemBackground))
            .cornerRadius(12)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
    }

    private func getItemIcon(for category: ClothingCategory) -> String {
        switch category {
        case .tops:
            return "tshirt.fill"
        case .bottoms:
            return "rectangle.fill"
        case .dresses:
            return "dress.fill"
        case .outerwear:
            return "person.fill.turn.right"
        case .footwear:
            return "shoeprints.fill"
        case .accessories:
            return "eyeglasses"
        case .swimwear:
            return "figure.pool.swim"
        case .activewear:
            return "figure.run"
        case .formalWear:
            return "necktie"
        }
    }
}

#Preview {
    NavigationStack {
        VacationResultsView(
            recommendations: [
                OutfitRecommendation(
                    name: "Beach Day Outfit",
                    description: "Perfect for swimming in warm weather with a casual aesthetic. Pack your swimwear and a quick-dry cover-up.",
                    clothingItems: [
                        ClothingItem(
                            name: "Swim Trunks",
                            category: .swimwear,
                            brand: nil,
                            description: "Quick-drying swim trunks perfect for beach or pool",
                            suitableWeather: ["warm", "hot"],
                            suitableActivities: [.swimming],
                            priceRange: .midRange,
                            imageUrl: nil
                        ),
                        ClothingItem(
                            name: "Cover-Up Shirt",
                            category: .tops,
                            brand: nil,
                            description: "Lightweight shirt to wear over swimwear",
                            suitableWeather: ["warm", "hot"],
                            suitableActivities: [.swimming, .sightseeing],
                            priceRange: .midRange,
                            imageUrl: nil
                        )
                    ],
                    occasions: [.swimming],
                    weatherSuitability: "warm, sunny",
                    style: .casual
                )
            ],
            photoViewModel: PhotoViewModel()
        )
    }
}