//
//  StyleCard.swift
//  anywear
//
//  Card component for displaying style options
//

import SwiftUI

struct StyleCard: View {
    let style: StyleOption
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 12) {
                ZStack {
                    Circle()
                        .fill(style.color.opacity(0.15))
                        .frame(width: 50, height: 50)

                    Image(systemName: style.iconName)
                        .font(.title2)
                        .foregroundColor(style.color)
                }

                Text(style.name)
                    .font(.headline)
                    .foregroundColor(.primary)
                    .lineLimit(1)

                Text(style.description)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

                if !style.hashtags.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 4) {
                            ForEach(style.hashtags, id: \.self) { hashtag in
                                Text(hashtag)
                                    .font(.system(size: 10))
                                    .foregroundColor(.accentColor)
                            }
                        }
                    }
                }

                if isSelected {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                        Text("Selected")
                            .font(.caption)
                            .foregroundColor(.green)
                    }
                }
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(isSelected ? Color.accentColor.opacity(0.1) : Color.secondary.opacity(0.1))
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isSelected ? Color.accentColor : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    StyleCard(
        style: StyleOption.allStyles[0],
        isSelected: false,
        action: {}
    )
    .padding()
}
