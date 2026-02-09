//
//  ResultView.swift
//  anywear
//
//  Displays the generated styled image with save/share options
//

import SwiftUI

struct ResultView: View {
    @ObservedObject var photoViewModel: PhotoViewModel
    @ObservedObject var styleViewModel: StyleViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showingShareSheet = false
    @State private var showingSaveConfirmation = false
    @State private var showingError = false
    @State private var errorMessage = ""
    @State private var isSaving = false

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                resultHeader

                comparisonSection

                if case .success(let image) = photoViewModel.generationState {
                    generatedImageSection(image)
                } else if case .loading = photoViewModel.generationState {
                    loadingSection
                } else if case .failure(let error) = photoViewModel.generationState {
                    errorSection(error)
                }

                actionButtons
            }
            .padding()
        }
        .navigationTitle("Result")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingShareSheet) {
            if case .success(let image) = photoViewModel.generationState {
                ShareSheet(items: [image])
            }
        }
        .alert("Saved!", isPresented: $showingSaveConfirmation) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Your styled photo has been saved to your photo library.")
        }
        .alert("Error", isPresented: $showingError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage)
        }
    }

    private var resultHeader: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let style = styleViewModel.selectedStyle {
                HStack {
                    Image(systemName: style.iconName)
                        .foregroundColor(style.color)
                    Text(style.name)
                        .font(.headline)
                }
            }

            if let useCase = styleViewModel.selectedUseCase {
                HStack {
                    Image(systemName: useCase.iconName)
                        .foregroundColor(.secondary)
                    Text(useCase.name)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var comparisonSection: some View {
        HStack(spacing: 16) {
            if let capturedPhoto = photoViewModel.capturedPhoto {
                VStack(spacing: 4) {
                    Text("Original")
                        .font(.caption)
                        .foregroundColor(.secondary)

                    Image(uiImage: capturedPhoto.image)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 150, height: 150)
                        .clipped()
                        .cornerRadius(12)
                }
            }

            if case .success(let styledImage) = photoViewModel.generationState {
                VStack(spacing: 4) {
                    Text("Styled")
                        .font(.caption)
                        .foregroundColor(.secondary)

                    Image(uiImage: styledImage)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 150, height: 150)
                        .clipped()
                        .cornerRadius(12)
                }
            }
        }
        .padding()
        .background(Color.secondary.opacity(0.1))
        .cornerRadius(16)
    }

    private func generatedImageSection(_ image: UIImage) -> some View {
        VStack(spacing: 16) {
            Image(uiImage: image)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .cornerRadius(16)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.secondary.opacity(0.2), lineWidth: 1)
                )

            if let weatherData = styleViewModel.weatherData {
                WeatherBadge(weatherData: weatherData, date: styleViewModel.selectedDate)
            }
        }
    }

    private var loadingSection: some View {
        VStack(spacing: 20) {
            ProgressView()
                .scaleEffect(1.5)

            VStack(spacing: 8) {
                Text("Creating Your Style")
                    .font(.headline)

                Text("This may take a moment...")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
        .padding(40)
        .frame(maxWidth: .infinity)
        .background(Color.secondary.opacity(0.1))
        .cornerRadius(16)
    }

    private func errorSection(_ error: String) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 48))
                .foregroundColor(.orange)

            Text("Generation Failed")
                .font(.headline)

            Text(error)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)

            Button {
                retryGeneration()
            } label: {
                Label("Try Again", systemImage: "arrow.clockwise")
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color.orange.opacity(0.1))
        .cornerRadius(16)
    }

    private var actionButtons: some View {
        VStack(spacing: 12) {
            if case .success(let image) = photoViewModel.generationState {
                HStack(spacing: 16) {
                    Button {
                        saveToLibrary(image)
                    } label: {
                        Label("Save", systemImage: "square.and.arrow.down")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .disabled(isSaving)

                    Button {
                        showingShareSheet = true
                    } label: {
                        Label("Share", systemImage: "square.and.arrow.up")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                }

                Button {
                    startNewCreation()
                } label: {
                    Label("Create Another", systemImage: "plus")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            } else if case .failure = photoViewModel.generationState {
                Button {
                    startNewCreation()
                } label: {
                    Label("Start Over", systemImage: "arrow.counterclockwise")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(.top)
    }

    private func saveToLibrary(_ image: UIImage) {
        isSaving = true
        photoViewModel.saveToPhotoLibrary(image) { success in
            isSaving = false
            if success {
                showingSaveConfirmation = true
            } else {
                errorMessage = "Failed to save photo. Please check your photo library permissions."
                showingError = true
            }
        }
    }

    private func retryGeneration() {
        guard let style = styleViewModel.selectedStyle,
              let useCase = styleViewModel.selectedUseCase else { return }

        photoViewModel.generateStyledImage(
            style: style,
            useCase: useCase,
            weatherData: styleViewModel.weatherData
        )
    }

    private func startNewCreation() {
        photoViewModel.reset()
        styleViewModel.resetSelection()
        dismiss()
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

#Preview {
    NavigationStack {
        ResultView(
            photoViewModel: PhotoViewModel(),
            styleViewModel: StyleViewModel()
        )
    }
}
