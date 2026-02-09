//
//  PromptCard.swift
//  anywear
//
//  Reusable prompt card component for the redesigned photo editing platform
//

import SwiftUI

struct PromptCard: View {
    let prompt: Prompt
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 8) {
                // Prompt text preview
                Text(prompt.text)
                    .font(.subheadline)
                    .lineLimit(3)
                    .foregroundColor(.primary)

                Divider()

                // Metadata
                HStack {
                    // Category
                    HStack(spacing: 4) {
                        Image(systemName: prompt.icon)
                            .font(.caption)
                            .foregroundColor(.accentColor)
                        Text(prompt.categoryName)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }

                    Spacer()

                    // Favorite indicator
                    if prompt.isFavorite {
                        Image(systemName: "heart.fill")
                            .font(.caption)
                            .foregroundColor(.red)
                    }

                    // Usage count
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.triangle.2.circlepath")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("\(prompt.usageCount)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.top, 4)
            }
            .padding(12)
            .background(Color(.secondarySystemBackground))
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    PromptCard(
        prompt: Prompt(
            text: "A professional headshot with a clean white background, business attire, and confident expression",
            category: "Portrait",
            tags: ["professional", "headshot", "business"],
            isFavorite: true,
            usageCount: 42
        )
    ) {
        print("Prompt tapped")
    }
    .frame(width: 250)
    .padding()
}