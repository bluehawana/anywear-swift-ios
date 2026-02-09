//
//  ProductVisualizationView.swift
//  anywear
//
//  View for visualizing products from promotional emails
//

import SwiftUI

struct ProductVisualizationView: View {
    let product: Product
    @ObservedObject var photoViewModel: PhotoViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showingResult = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    headerSection

                    productInfoSection

                    if let capturedPhoto = photoViewModel.capturedPhoto {
                        photoPreviewSection(photo: capturedPhoto)
                    }

                    actionButtonsSection
                }
                .padding()
            }
            .navigationTitle("Try On")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .navigationDestination(isPresented: $showingResult) {
                if case .success(let image) = photoViewModel.generationState,
                   let result = photoViewModel.currentResult {
                    ResultView(
                        photoViewModel: photoViewModel,
                        styleViewModel: StyleViewModel()
                    )
                }
            }
        }
    }

    private var headerSection: some View {
        VStack(spacing: 16) {
            Image(systemName: product.categoryIcon)
                .font(.system(size: 48))
                .foregroundColor(.accentColor)

            Text("Visualize This Product")
                .font(.title2)
                .fontWeight(.bold)

            if let brand = product.brand, !brand.isEmpty {
                Text("See how the \(product.name) from \(brand) would look on you")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            } else {
                Text("See how the \(product.name) would look on you")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }

            if let occasion = product.occasion, !occasion.isEmpty {
                Text("Perfect for: \(occasion)")
                    .font(.caption)
                    .fontWeight(.medium)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.accentColor.opacity(0.1))
                    .foregroundColor(.accentColor)
                    .cornerRadius(15)
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }

    private var productInfoSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(product.displayName)
                .font(.title3)
                .fontWeight(.bold)

            if !product.description.isEmpty {
                Text(product.description)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }

            // Product details grid
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                if !product.category.isEmpty {
                    detailCell(
                        icon: "tag.fill",
                        title: "Category",
                        value: product.category
                    )
                }

                if !product.color.isEmpty {
                    detailCell(
                        icon: "paintpalette.fill",
                        title: "Color",
                        value: product.color
                    )
                }

                if !product.material.isEmpty {
                    detailCell(
                        icon: "waveform.path.ecg.rectangle",
                        title: "Material",
                        value: product.material
                    )
                }

                if let price = product.price {
                    detailCell(
                        icon: "dollarsign.circle.fill",
                        title: "Price",
                        value: String(format: "$%.2f", price)
                    )
                }

                if let brand = product.brand, !brand.isEmpty {
                    detailCell(
                        icon: "building.2.fill",
                        title: "Brand",
                        value: brand
                    )
                }

                if let occasion = product.occasion, !occasion.isEmpty {
                    detailCell(
                        icon: "calendar.badge.clock",
                        title: "Occasion",
                        value: occasion
                    )
                }
            }
            .padding()
            .background(Color(.secondarySystemBackground))
            .cornerRadius(12)

            // Tags
            if !product.tags.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Tags")
                        .font(.headline)

                    FlowLayoutView(
                        items: product.tags,
                        itemSpacing: 8,
                        lineHeight: 30
                    ) { tag in
                        Text(tag)
                            .font(.subheadline)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color.accentColor.opacity(0.1))
                            .foregroundColor(.accentColor)
                            .cornerRadius(15)
                    }
                }
            }
        }
    }

    private func detailCell(icon: String, title: String, value: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .foregroundColor(.accentColor)
                .frame(width: 20)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(value)
                    .font(.subheadline)
                    .fontWeight(.medium)
            }

            Spacer()
        }
    }

    private func photoPreviewSection(photo: UserPhoto) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Your Photo")
                .font(.headline)

            Image(uiImage: photo.image)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(height: 250)
                .clipped()
                .cornerRadius(16)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.secondary.opacity(0.2), lineWidth: 1)
                )

            Text("We'll visualize the \(product.name) on this photo")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
    }

    private var actionButtonsSection: some View {
        VStack(spacing: 12) {
            Button {
                visualizeProduct()
            } label: {
                HStack {
                    if case .loading = photoViewModel.generationState {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    } else {
                        Image(systemName: "eye.fill")
                        Text("Try On \(product.name)")
                    }
                }
                .frame(maxWidth: .infinity)
                .padding()
            }
            .buttonStyle(.borderedProminent)
            .disabled(photoViewModel.generationState == .loading || photoViewModel.capturedPhoto == nil)

            Button {
                // Reset and select new photo
                photoViewModel.reset()
            } label: {
                HStack {
                    Image(systemName: "photo.on.rectangle.angled")
                    Text("Change Photo")
                }
                .frame(maxWidth: .infinity)
                .padding()
            }
            .buttonStyle(.bordered)
        }
    }

    private func visualizeProduct() {
        guard let photo = photoViewModel.capturedPhoto else { return }

        photoViewModel.generationState = .loading

        ProductVisualizationService.shared.visualizeProduct(
            product: product,
            on: photo.image
        ) { result in
            DispatchQueue.main.async {
                switch result {
                case .success(let styledImage):
                    let result = GenerationResult(
                        originalPhoto: photo,
                        styledImage: styledImage,
                        style: StyleOption(
                            name: product.name,
                            description: "Visualized \(product.name) from email",
                            hashtags: product.tags,
                            prompt: "Visualize \(product.name)",
                            iconName: product.categoryIcon,
                            color: .blue
                        ),
                        useCase: UseCaseOption.allCases.first ?? UseCaseOption.allCases[0],
                        weatherData: nil,
                        createdAt: Date()
                    )
                    photoViewModel.currentResult = result
                    photoViewModel.history.insert(result, at: 0)
                    photoViewModel.generationState = .success(styledImage)
                    showingResult = true

                case .failure(let error):
                    photoViewModel.generationState = .failure(error.localizedDescription)
                }
            }
        }
    }
}

#Preview {
    ProductVisualizationView(
        product: Product(
            name: "Winter Downcoat",
            description: "Stay warm and stylish this winter with our premium downcoat",
            category: "Coat",
            tags: ["winter", "warm", "premium"],
            color: "Navy Blue",
            material: "Water-resistant Nylon",
            price: 199.99
        ),
        photoViewModel: PhotoViewModel()
    )
}