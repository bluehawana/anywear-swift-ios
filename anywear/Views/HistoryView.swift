//
//  HistoryView.swift
//  anywear
//
//  View displaying history of generated styled photos
//

import SwiftUI

struct HistoryView: View {
    @StateObject private var photoViewModel = PhotoViewModel()
    @State private var selectedResult: GenerationResult?

    var body: some View {
        NavigationStack {
            Group {
                if photoViewModel.history.isEmpty {
                    emptyState
                } else {
                    historyList
                }
            }
            .navigationTitle("History")
            .toolbar {
                if !photoViewModel.history.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            photoViewModel.clearHistory()
                        } label: {
                            Image(systemName: "trash")
                        }
                    }
                }
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 20) {
            Image(systemName: "clock.arrow.circlepath")
                .font(.system(size: 64))
                .foregroundColor(.secondary)

            Text("No History Yet")
                .font(.title2)
                .fontWeight(.semibold)

            Text("Your generated styled photos will appear here")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }

    private var historyList: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(photoViewModel.history) { result in
                    HistoryCard(result: result) {
                        selectedResult = result
                    }
                }
            }
            .padding()
        }
        .sheet(item: $selectedResult) { result in
            if let image = result.styledImage {
                HistoryDetailSheet(image: image, result: result)
            }
        }
    }
}

struct HistoryCard: View {
    let result: GenerationResult
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                if let styledImage = result.styledImage {
                    Image(uiImage: styledImage)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 80, height: 80)
                        .clipped()
                        .cornerRadius(8)
                } else {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.secondary.opacity(0.2))
                        .frame(width: 80, height: 80)
                        .overlay(
                            Image(systemName: "photo")
                                .foregroundColor(.secondary)
                        )
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(result.style.name)
                        .font(.headline)
                        .foregroundColor(.primary)

                    Text(result.useCase.name)
                        .font(.subheadline)
                        .foregroundColor(.secondary)

                    Text(result.createdAt, style: .date)
                        .font(.caption)
                        .foregroundColor(.secondary.opacity(0.8))
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(Color.secondary.opacity(0.1))
            .cornerRadius(12)
        }
        .buttonStyle(.plain)
    }
}

struct HistoryDetailSheet: View {
    let image: UIImage
    let result: GenerationResult
    @Environment(\.dismiss) private var dismiss
    @State private var showingShareSheet = false
    @State private var showingSaveConfirmation = false
    @State private var isSaving = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .cornerRadius(16)

                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image(systemName: result.style.iconName)
                                .foregroundColor(result.style.color)
                            Text(result.style.name)
                                .font(.headline)
                        }

                        HStack {
                            Image(systemName: result.useCase.iconName)
                                .foregroundColor(.secondary)
                            Text(result.useCase.name)
                                .font(.subheadline)
                        }

                        if let weatherData = result.weatherData {
                            HStack {
                                Image(systemName: "cloud.sun.fill")
                                    .foregroundColor(.orange)
                                if let temp = weatherData.temperature(for: result.createdAt) {
                                    Text(temp)
                                }
                            }
                            .font(.subheadline)
                        }

                        Text(result.createdAt, style: .date)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    HStack(spacing: 16) {
                        Button {
                            saveImage()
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
                }
                .padding()
            }
            .navigationTitle("Result Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showingShareSheet) {
                ShareSheet(items: [image])
            }
            .alert("Saved!", isPresented: $showingSaveConfirmation) {
                Button("OK", role: .cancel) {}
            }
        }
    }

    private func saveImage() {
        isSaving = true
        PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
            guard status == .authorized || status == .limited else {
                DispatchQueue.main.async { isSaving = false }
                return
            }

            PHPhotoLibrary.shared().performChanges {
                PHAssetChangeRequest.creationRequestForAsset(from: image)
            } completionHandler: { success, _ in
                DispatchQueue.main.async {
                    isSaving = false
                    if success {
                        showingSaveConfirmation = true
                    }
                }
            }
        }
    }
}

#Preview {
    HistoryView()
}
