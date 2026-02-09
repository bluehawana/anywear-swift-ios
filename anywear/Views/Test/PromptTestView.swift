//
//  PromptTestView.swift
//  anywear
//
//  View for testing custom prompts with the Gemini model
//

import SwiftUI

struct PromptTestView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var photoViewModel: PhotoViewModel
    @State private var customPrompt = ""
    @State private var selectedUseCase = UseCaseOption.allCases.first ?? UseCaseOption.allCases[0]
    @State private var showingResult = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    headerSection

                    if let capturedPhoto = photoViewModel.capturedPhoto {
                        photoPreviewSection(photo: capturedPhoto)
                    }

                    promptInputSection

                    useCaseSection

                    actionButtonsSection
                }
                .padding()
            }
            .navigationTitle("Test Custom Prompt")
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
            Image(systemName: "testtube.2")
                .font(.largeTitle)
                .foregroundColor(.accentColor)

            Text("Test Custom Prompts")
                .font(.title2)
                .fontWeight(.bold)

            Text("Enter your own prompt to test with the AI model")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.bottom)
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

            Text("The AI will transform this photo based on your custom prompt")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
    }

    private var promptInputSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Custom Prompt")
                .font(.headline)

            TextEditor(text: $customPrompt)
                .frame(height: 150)
                .padding(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.secondary.opacity(0.2), lineWidth: 1)
                )
                .autocapitalization(.sentences)

            Text("Describe exactly what you want the AI to generate. Be specific about styling, setting, and mood.")
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }

    private var useCaseSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Aspect Ratio")
                .font(.headline)

            Picker("Use Case", selection: $selectedUseCase) {
                ForEach(UseCaseOption.allCases, id: \.name) { useCase in
                    Text(useCase.name).tag(useCase)
                }
            }
            .pickerStyle(.menu)
            .padding()
            .background(Color(.secondarySystemBackground))
            .cornerRadius(12)

            Text("Select the aspect ratio that best fits your desired output")
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }

    private var actionButtonsSection: some View {
        VStack(spacing: 12) {
            Button {
                generateWithCustomPrompt()
            } label: {
                HStack {
                    if case .loading = photoViewModel.generationState {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    } else {
                        Image(systemName: "play.fill")
                        Text("Generate with Custom Prompt")
                    }
                }
                .frame(maxWidth: .infinity)
                .padding()
            }
            .buttonStyle(.borderedProminent)
            .disabled(photoViewModel.generationState == .loading ||
                     photoViewModel.capturedPhoto == nil ||
                     customPrompt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

            Button {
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
            .disabled(photoViewModel.generationState == .loading)
        }
    }

    private func generateWithCustomPrompt() {
        guard let photo = photoViewModel.capturedPhoto else { return }
        guard !customPrompt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }

        photoViewModel.generationState = .loading

        // Create a custom StyleOption with the user's prompt
        let customStyle = StyleOption(
            name: "Custom Prompt",
            description: "User-defined custom prompt",
            hashtags: ["#custom", "#test"],
            prompt: customPrompt,
            iconName: "text.alignleft",
            color: .blue
        )

        GeminiService.shared.generateStyledImage(
            originalImage: photo.image,
            style: customStyle,
            useCase: selectedUseCase,
            weatherData: nil
        ) { result in
            DispatchQueue.main.async {
                switch result {
                case .success(let styledImage):
                    let result = GenerationResult(
                        originalPhoto: photo,
                        styledImage: styledImage,
                        style: customStyle,
                        useCase: selectedUseCase,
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
    PromptTestView(photoViewModel: PhotoViewModel())
}