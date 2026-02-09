//
//  UseCaseCard.swift
//  anywear
//
//  Card component for displaying use-case options
//

import SwiftUI

struct UseCaseCard: View {
    let useCase: UseCaseOption
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: useCase.iconName)
                        .font(.title2)
                        .foregroundColor(.accentColor)
                        .frame(width: 44, height: 44)
                        .background(Color.accentColor.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 10))

                    Spacer()

                    Text(useCase.aspectRatioString)
                        .font(.caption)
                        .fontWeight(.medium)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.secondary.opacity(0.2))
                        .cornerRadius(8)
                }

                Text(useCase.name)
                    .font(.headline)
                    .foregroundColor(.primary)

                Text(useCase.description)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)

                if isSelected {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                        Text("Selected")
                            .font(.caption)
                            .foregroundColor(.green)
                    }
                    .padding(.top, 4)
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
    UseCaseCard(
        useCase: UseCaseOption.allCases[0],
        isSelected: false,
        action: {}
    )
    .padding()
}
