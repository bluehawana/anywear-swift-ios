//
//  TemplateDetailView.swift
//  anywear
//
//  Detailed view for a specific template with apply functionality
//

import SwiftUI

struct TemplateDetailView: View {
    let template: Template
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var photoViewModel: PhotoViewModel = PhotoViewModel()
    @State private var showingImagePicker = false
    @State private var selectedImage: UIImage?

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Template preview
                templatePreviewSection

                // Template info
                templateInfoSection

                // Action buttons
                actionButtonsSection

                // Tags
                tagsSection

                // Prompt details
                promptDetailsSection
            }
            .padding()
        }
        .navigationTitle(template.name)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingImagePicker) {
            ImagePickerView(sourceType: .photoLibrary) { image in
                if let image = image {
                    selectedImage = image
                }
            }
        }
    }

    private var templatePreviewSection: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.secondary.opacity(0.1))
                .frame(height: 300)

            VStack(spacing: 12) {
                Image(systemName: template.icon)
                    .font(.system(size: 48))
                    .foregroundColor(.accentColor)

                Text("Template Preview")
                    .font(.headline)
                    .foregroundColor(.secondary)
            }
        }
        .cornerRadius(16)
    }

    private var templateInfoSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text(template.name)
                    .font(.title2)
                    .fontWeight(.bold)

                Spacer()

                if template.isPremium {
                    HStack(spacing: 4) {
                        Image(systemName: "crown.fill")
                            .foregroundColor(.yellow)
                        Text("Premium")
                            .fontWeight(.medium)
                            .foregroundColor(.yellow)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color.yellow.opacity(0.1))
                    .cornerRadius(8)
                }
            }

            Text(template.description)
                .font(.subheadline)
                .foregroundColor(.secondary)

            HStack(spacing: 20) {
                VStack(alignment: .center, spacing: 4) {
                    Text("Category")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(template.categoryName)
                        .font(.subheadline)
                        .fontWeight(.medium)
                }

                VStack(alignment: .center, spacing: 4) {
                    Text("Aspect Ratio")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(Int(template.aspectRatio.width)):\(Int(template.aspectRatio.height))")
                        .font(.subheadline)
                        .fontWeight(.medium)
                }

                VStack(alignment: .center, spacing: 4) {
                    Text("Difficulty")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(template.difficultyLevel.rawValue.capitalized)
                        .font(.subheadline)
                        .fontWeight(.medium)
                }
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color(.secondarySystemBackground))
            .cornerRadius(12)
        }
    }

    private var actionButtonsSection: some View {
        VStack(spacing: 12) {
            if selectedImage != nil {
                Button {
                    applyTemplate()
                } label: {
                    HStack {
                        if case .loading = photoViewModel.generationState {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        } else {
                            Image(systemName: "wand.and.stars")
                            Text("Apply Template")
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                }
                .buttonStyle(.borderedProminent)
                .disabled(photoViewModel.generationState == .loading)
            } else {
                Button {
                    showingImagePicker = true
                } label: {
                    HStack {
                        Image(systemName: "photo.on.rectangle.angled")
                        Text("Select Photo")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                }
                .buttonStyle(.borderedProminent)
            }

            Button {
                // Save template for later use
            } label: {
                HStack {
                    Image(systemName: "heart")
                    Text("Save to Favorites")
                }
                .frame(maxWidth: .infinity)
                .padding()
            }
            .buttonStyle(.bordered)
        }
    }

    private var tagsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Tags")
                .font(.headline)

            FlowLayoutView(
                items: template.tags,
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

    private var promptDetailsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("AI Prompt")
                .font(.headline)

            Text(template.prompt)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .padding()
                .background(Color(.secondarySystemBackground))
                .cornerRadius(12)
        }
    }

    private func applyTemplate() {
        guard let image = selectedImage else { return }

        photoViewModel.generationState = .loading

        PromptService.shared.generateImage(from: template, image: image) { result in
            DispatchQueue.main.async {
                switch result {
                case .success(let styledImage):
                    // For demo purposes, we'll just show the result
                    photoViewModel.generationState = .success(styledImage)

                case .failure(let error):
                    photoViewModel.generationState = .failure(error.localizedDescription)
                }
            }
        }
    }
}

// Simple flow layout implementation
struct FlowLayoutView<Data: RandomAccessCollection, Content: View>: View where Data.Element: Hashable {
    let items: Data
    let itemSpacing: CGFloat
    let lineHeight: CGFloat
    let content: (Data.Element) -> Content

    var body: some View {
        FlowLayout(itemSpacing: itemSpacing, lineHeight: lineHeight) {
            ForEach(items, id: \.self) { item in
                content(item)
            }
        }
    }
}

struct FlowLayout: Layout {
    var itemSpacing: CGFloat = 8
    var lineHeight: CGFloat = 30

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? 300
        var totalHeight: CGFloat = 0
        var currentLineWidth: CGFloat = 0
        var lineHeightMax: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if currentLineWidth + size.width > maxWidth {
                totalHeight += lineHeightMax + itemSpacing
                currentLineWidth = size.width
                lineHeightMax = size.height
            } else {
                currentLineWidth += size.width + itemSpacing
                lineHeightMax = max(lineHeightMax, size.height)
            }
        }

        totalHeight += lineHeightMax
        return CGSize(width: maxWidth, height: totalHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard !subviews.isEmpty else { return }

        let maxWidth = bounds.width
        var x = bounds.minX
        var y = bounds.minY
        var lineHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)

            if x + size.width > bounds.maxX {
                x = bounds.minX
                y += lineHeight + itemSpacing
                lineHeight = 0
            }

            subview.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(width: size.width, height: size.height))
            x += size.width + itemSpacing
            lineHeight = max(lineHeight, size.height)
        }
    }
}

#Preview {
    NavigationStack {
        TemplateDetailView(
            template: Template(
                name: "Professional Headshot",
                category: "Fashion & Style",
                description: "Create a polished professional headshot perfect for LinkedIn or corporate profiles",
                prompt: "Edit the photo to create a professional headshot with a clean, neutral background. The person should be wearing business attire with a confident, approachable expression.",
                tags: ["portrait", "professional", "headshot", "business", "linkedin"],
                aspectRatio: CGSize(width: 1, height: 1),
                difficultyLevel: .beginner,
                isPremium: false,
                previewImageName: nil,
                createdAt: Date()
            )
        )
    }
}