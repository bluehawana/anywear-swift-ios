//
//  HomeView.swift
//  anywear
//
//  Redesigned home view for the Fotor-like photo editing platform
//

import SwiftUI
import UIKit
import struct anywear.VacationPlannerView
import struct anywear.ProductUrlInputView
import struct anywear.PromptTestView

struct HomeView: View {
    @StateObject private var photoViewModel = PhotoViewModel()
    @StateObject private var styleViewModel = StyleViewModel()
    @State private var showingImagePicker = false
    @State private var imagePickerSourceType: UIImagePickerController.SourceType = .camera
    @State private var showingTemplateGallery = false
    @State private var showingPromptBuilder = false
    @State private var showingCommunityHub = false
    @State private var showingEmailPasteSheet = false
    @State private var showingUrlInputSheet = false
    @State private var showingPromptTestView = false
    @State private var emailContent = ""
    @State private var urlProduct: Product?

    // Template and prompt services
    @State private var templates: [Template] = []
    @State private var popularPrompts: [Prompt] = []
    @State private var communityPrompts: [CommunityPrompt] = []

    // Search
    @State private var searchText = ""

    var filteredTemplates: [Template] {
        if searchText.isEmpty {
            return Array(templates.prefix(6)) // Show first 6 templates
        } else {
            return templates.filter {
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                $0.description.localizedCaseInsensitiveContains(searchText) ||
                $0.tags.contains(where: { $0.localizedCaseInsensitiveContains(searchText) })
            }
        }
    }

    var filteredPrompts: [Prompt] {
        if searchText.isEmpty {
            return Array(popularPrompts.prefix(3)) // Show first 3 prompts
        } else {
            return popularPrompts.filter {
                $0.text.localizedCaseInsensitiveContains(searchText) ||
                $0.tags.contains(where: { $0.localizedCaseInsensitiveContains(searchText) })
            }
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    headerSection

                    if photoViewModel.capturedPhoto != nil {
                        photoActionsSection
                    } else {
                        photoInputSection
                    }

                    templatesSection

                    promptsSection

                    communitySection

                    Spacer(minLength: 40)
                }
                .padding()
            }
            .navigationTitle("anywear")
            .navigationBarTitleDisplayMode(.large)
            .searchable(text: $searchText, prompt: "Search templates and prompts")
            .onAppear {
                loadData()
                photoViewModel.checkPermissions()
            }
            .sheet(isPresented: $showingImagePicker) {
                ImagePickerView(sourceType: imagePickerSourceType) { image in
                    if let image = image {
                        let source: PhotoSource = imagePickerSourceType == .camera ? .camera : .library
                        photoViewModel.setPhoto(image, source: source)
                    }
                }
            }
            .sheet(isPresented: $showingEmailPasteSheet) {
                EmailPasteView { subject, body in
                    processEmailContent(subject: subject, body: body)
                }
            }
            .sheet(isPresented: $showingUrlInputSheet) {
                ProductUrlInputView { product in
                    urlProduct = product
                    showingProductVisualization = true
                }
            }
            .sheet(isPresented: $showingPromptTestView) {
                PromptTestView(photoViewModel: photoViewModel)
            }
            .sheet(isPresented: $showingProductVisualization) {
                if let product = emailProduct ?? urlProduct {
                    ProductVisualizationView(product: product, photoViewModel: photoViewModel)
                }
            }
        }
    }

    private var headerSection: some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("AI Photo Studio")
                        .font(.largeTitle)
                        .fontWeight(.bold)

                    Text("Transform your photos with AI-powered editing")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }

                Spacer()

                Image(systemName: "sparkles")
                    .font(.title)
                    .foregroundColor(.accentColor)
            }

            Divider()
        }
    }

    private var photoInputSection: some View {
        VStack(spacing: 16) {
            Text("Start Creating")
                .font(.title2)
                .fontWeight(.semibold)

            Text("Upload a photo or take a new one to get started")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)

            HStack(spacing: 12) {
                Button {
                    imagePickerSourceType = .camera
                    showingImagePicker = true
                } label: {
                    VStack(spacing: 8) {
                        Image(systemName: "camera.fill")
                            .font(.title2)
                        Text("Camera")
                            .font(.subheadline)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(12)
                }

                Button {
                    imagePickerSourceType = .photoLibrary
                    showingImagePicker = true
                } label: {
                    VStack(spacing: 8) {
                        Image(systemName: "photo.on.rectangle.angled")
                            .font(.title2)
                        Text("Library")
                            .font(.subheadline)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.green.opacity(0.1))
                    .cornerRadius(12)
                }
            }

            HStack(spacing: 12) {
                Button {
                    showingEmailPasteSheet = true
                } label: {
                    VStack(spacing: 8) {
                        Image(systemName: "envelope.fill")
                            .font(.title2)
                        Text("Paste Email")
                            .font(.subheadline)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.orange.opacity(0.1))
                    .cornerRadius(12)
                }

                Button {
                    showingUrlInputSheet = true
                } label: {
                    VStack(spacing: 8) {
                        Image(systemName: "link")
                            .font(.title2)
                        Text("Product URL")
                            .font(.subheadline)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.purple.opacity(0.1))
                    .cornerRadius(12)
                }
            }

            HStack(spacing: 12) {
                Button {
                    showingPromptTestView = true
                } label: {
                    VStack(spacing: 8) {
                        Image(systemName: "testtube.2")
                            .font(.title2)
                        Text("Test Prompt")
                            .font(.subheadline)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.teal.opacity(0.1))
                    .cornerRadius(12)
                }

                NavigationLink {
                    VacationPlannerView(photoViewModel: photoViewModel)
                } label: {
                    VStack(spacing: 8) {
                        Image(systemName: "airplane")
                            .font(.title2)
                        Text("Vacation")
                            .font(.subheadline)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.indigo.opacity(0.1))
                    .cornerRadius(12)
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }

    private var photoActionsSection: some View {
        VStack(spacing: 16) {
            if let capturedPhoto = photoViewModel.capturedPhoto {
                VStack(spacing: 12) {
                    Image(uiImage: capturedPhoto.image)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(height: 200)
                        .clipped()
                        .cornerRadius(16)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color.secondary.opacity(0.2), lineWidth: 1)
                        )

                    HStack {
                        Button {
                            photoViewModel.reset()
                        } label: {
                            Label("Retake", systemImage: "arrow.counterclockwise")
                                .font(.subheadline.weight(.medium))
                        }
                        .buttonStyle(.bordered)

                        Spacer()

                        Button {
                            showingTemplateGallery = true
                        } label: {
                            Label("Apply Template", systemImage: "rectangle.3.group")
                                .font(.subheadline.weight(.medium))
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
            }
        }
    }

    private var templatesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Featured Templates")
                    .font(.title3)
                    .fontWeight(.semibold)

                Spacer()

                NavigationLink("See All") {
                    TemplateGalleryView()
                }
                .font(.subheadline)
            }

            if filteredTemplates.isEmpty && !searchText.isEmpty {
                emptySearchState(type: "templates")
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        ForEach(filteredTemplates) { template in
                            TemplateCard(template: template) {
                                applyTemplate(template)
                            }
                        }
                    }
                    .padding(.horizontal, 1)
                }
            }
        }
    }

    private var promptsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Popular Prompts")
                    .font(.title3)
                    .fontWeight(.semibold)

                Spacer()

                NavigationLink("See All") {
                    PromptListView()
                }
                .font(.subheadline)
            }

            if filteredPrompts.isEmpty && !searchText.isEmpty {
                emptySearchState(type: "prompts")
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        ForEach(filteredPrompts) { prompt in
                            PromptCard(prompt: prompt) {
                                applyPrompt(prompt)
                            }
                        }
                    }
                    .padding(.horizontal, 1)
                }
            }

            Button {
                showingPromptBuilder = true
            } label: {
                Label("Create Custom Prompt", systemImage: "plus.rectangle")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(12)
            }
        }
    }

    private var communitySection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Nanobanana Community")
                    .font(.title3)
                    .fontWeight(.semibold)

                Spacer()

                NavigationLink("Explore") {
                    CommunityHubView()
                }
                .font(.subheadline)
            }

            VStack(spacing: 12) {
                HStack {
                    Image(systemName: "person.2.fill")
                        .foregroundColor(.blue)
                    Text("Join the creative community")
                        .font(.subheadline)
                    Spacer()
                }

                HStack {
                    Image(systemName: "heart.fill")
                        .foregroundColor(.pink)
                    Text("\(communityPrompts.count) shared prompts")
                        .font(.subheadline)
                    Spacer()
                }

                HStack {
                    Image(systemName: "star.fill")
                        .foregroundColor(.yellow)
                    Text("Top creators showcased")
                        .font(.subheadline)
                    Spacer()
                }
            }
            .padding()
            .background(Color(.secondarySystemBackground))
            .cornerRadius(12)
        }
    }

    private func emptySearchState(type: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .font(.title)
                .foregroundColor(.secondary)

            Text("No \(type) found")
                .font(.subheadline)
                .foregroundColor(.secondary)

            Text("Try a different search term")
                .font(.caption)
                .foregroundColor(.secondary.opacity(0.8))
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }

    private func loadData() {
        templates = TemplateService.shared.getFeaturedTemplates()
        popularPrompts = PromptService.shared.getPopularPrompts()
        communityPrompts = PromptService.shared.getPopularCommunityPrompts()
    }

    private func applyTemplate(_ template: Template) {
        guard let photo = photoViewModel.capturedPhoto else {
            // Handle error - no photo selected
            return
        }

        photoViewModel.generationState = .loading

        PromptService.shared.generateImage(from: template, image: photo.image) { result in
            DispatchQueue.main.async {
                switch result {
                case .success(let styledImage):
                    let result = GenerationResult(
                        originalPhoto: photo,
                        styledImage: styledImage,
                        style: StyleOption(
                            name: template.name,
                            description: template.description,
                            hashtags: template.tags,
                            prompt: template.prompt,
                            iconName: template.icon,
                            color: .blue
                        ),
                        useCase: UseCaseOption.allCases.first ?? UseCaseOption.allCases[0],
                        weatherData: nil,
                        createdAt: Date()
                    )
                    photoViewModel.currentResult = result
                    photoViewModel.history.insert(result, at: 0)
                    photoViewModel.generationState = .success(styledImage)

                case .failure(let error):
                    photoViewModel.generationState = .failure(error.localizedDescription)
                }
            }
        }
    }

    private func applyPrompt(_ prompt: Prompt) {
        guard let photo = photoViewModel.capturedPhoto else {
            // Handle error - no photo selected
            return
        }

        photoViewModel.generationState = .loading

        PromptService.shared.generateImage(from: prompt.text, image: photo.image) { result in
            DispatchQueue.main.async {
                switch result {
                case .success(let styledImage):
                    // Increment usage count
                    PromptService.shared.incrementUsageCount(for: prompt)

                    let result = GenerationResult(
                        originalPhoto: photo,
                        styledImage: styledImage,
                        style: StyleOption(
                            name: "Custom Prompt",
                            description: prompt.text,
                            hashtags: prompt.tags,
                            prompt: prompt.text,
                            iconName: "text.alignleft",
                            color: .blue
                        ),
                        useCase: UseCaseOption.allCases.first ?? UseCaseOption.allCases[0],
                        weatherData: nil,
                        createdAt: Date()
                    )
                    photoViewModel.currentResult = result
                    photoViewModel.history.insert(result, at: 0)
                    photoViewModel.generationState = .success(styledImage)

                case .failure(let error):
                    photoViewModel.generationState = .failure(error.localizedDescription)
                }
            }
        }
    }

    @State private var showingProductVisualization = false
    @State private var emailProduct: Product?

    private func processEmailContent(subject: String, body: String) {
        // Parse the email content to extract product information
        let product = ProductVisualizationService.shared.createProductFromEmailContent(
            subject: subject,
            body: body
        )

        print("Created product from email:")
        print("Name: \(product.name)")
        print("Category: \(product.category)")
        print("Description: \(product.description)")

        // Store the product and show the visualization view
        emailProduct = product
        showingProductVisualization = true
    }
}

#Preview {
    HomeView()
}