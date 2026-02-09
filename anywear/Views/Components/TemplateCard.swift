//
//  TemplateCard.swift
//  anywear
//
//  Reusable template card component for the redesigned photo editing platform
//

import SwiftUI

struct TemplateCard: View {
    let template: Template
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 8) {
                // Preview area
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.secondary.opacity(0.1))
                        .frame(height: 120)

                    // Placeholder for template preview
                    VStack(spacing: 4) {
                        Image(systemName: template.icon)
                            .font(.title2)
                            .foregroundColor(.accentColor)

                        Text(template.categoryName)
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                }

                // Template info
                VStack(alignment: .leading, spacing: 4) {
                    Text(template.name)
                        .font(.headline)
                        .lineLimit(1)

                    Text(template.description)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(2)

                    // Tags
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(template.tags.prefix(3), id: \.self) { tag in
                                Text(tag)
                                    .font(.caption2)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(Color.accentColor.opacity(0.1))
                                    .foregroundColor(.accentColor)
                                    .cornerRadius(4)
                            }
                        }
                    }
                    .padding(.top, 2)

                    // Premium indicator
                    if template.isPremium {
                        HStack {
                            Image(systemName: "crown.fill")
                                .font(.caption)
                                .foregroundColor(.yellow)

                            Text("Premium")
                                .font(.caption2)
                                .fontWeight(.medium)
                                .foregroundColor(.yellow)
                        }
                        .padding(.top, 2)
                    }
                }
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
    TemplateCard(
        template: Template(
            name: "Professional Headshot",
            category: "Fashion & Style",
            description: "Create a polished professional headshot perfect for LinkedIn or corporate profiles",
            prompt: "Professional headshot with clean background",
            tags: ["portrait", "professional", "headshot"],
            aspectRatio: CGSize(width: 1, height: 1),
            difficultyLevel: .beginner,
            isPremium: false,
            previewImageName: nil,
            createdAt: Date()
        )
    ) {
        print("Template tapped")
    }
    .frame(width: 200)
    .padding()
}