//
//  UseCaseSelectionView.swift
//  anywear
//
//  View for selecting use-case presets
//

import SwiftUI

struct UseCaseSelectionView: View {
    @ObservedObject var styleViewModel: StyleViewModel
    @ObservedObject var photoViewModel: PhotoViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showingLocationDate = false
    @State private var showingResult = false

    private let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                selectedStyleSummary

                headerSection

                useCaseGridSection

                if styleViewModel.selectedUseCase != nil {
                    locationDateSection
                }
            }
            .padding()
        }
        .navigationTitle("Use Case")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: $showingResult) {
            ResultView(
                photoViewModel: photoViewModel,
                styleViewModel: styleViewModel
            )
        }
    }

    private var selectedStyleSummary: some View {
        HStack(spacing: 12) {
            if let style = styleViewModel.selectedStyle {
                Image(systemName: style.iconName)
                    .font(.title2)
                    .foregroundColor(style.color)
                    .frame(width: 44, height: 44)
                    .background(style.color.opacity(0.1))
                    .clipShape(Circle())

                VStack(alignment: .leading) {
                    Text(style.name)
                        .font(.headline)
                    Text(style.description)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            Spacer()

            Button("Change") {
                dismiss()
            }
            .font(.subheadline)
        }
        .padding()
        .background(Color.secondary.opacity(0.1))
        .cornerRadius(12)
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Where will you use this?")
                .font(.title2)
                .fontWeight(.bold)

            Text("Select the platform or purpose for your styled photo")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
    }

    private var useCaseGridSection: some View {
        LazyVGrid(columns: columns, spacing: 16) {
            ForEach(styleViewModel.useCases) { useCase in
                UseCaseCard(
                    useCase: useCase,
                    isSelected: styleViewModel.selectedUseCase?.id == useCase.id
                ) {
                    styleViewModel.selectUseCase(useCase)
                }
            }
        }
    }

    private var locationDateSection: some View {
        VStack(spacing: 16) {
            if let style = styleViewModel.selectedStyle,
               let useCase = styleViewModel.selectedUseCase {
                VStack(spacing: 12) {
                    Text("Weather-aware styling")
                        .font(.headline)

                    Text("Get personalized recommendations based on your local weather")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.accentColor.opacity(0.1))
                .cornerRadius(12)

                Button {
                    showingResult = true
                } label: {
                    HStack {
                        if photoViewModel.generationState == .loading {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        } else {
                            Image(systemName: "sparkles")
                            Text("Generate Styled Photo")
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.accentColor)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }
                .disabled(photoViewModel.generationState == .loading)
            }

            Button {
                showingResult = true
            } label: {
                HStack {
                    Image(systemName: "lightbulb")
                    Text("Skip weather, generate now")
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.secondary.opacity(0.1))
                .cornerRadius(12)
            }
        }
        .padding(.top)
    }
}

#Preview {
    NavigationStack {
        UseCaseSelectionView(
            styleViewModel: StyleViewModel(),
            photoViewModel: PhotoViewModel()
        )
    }
}
