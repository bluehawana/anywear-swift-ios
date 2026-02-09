//
//  SettingsView.swift
//  anywear
//
//  App settings and API key configuration
//

import SwiftUI

struct SettingsView: View {
    @State private var geminiApiKey: String = ""
    @State private var nanobananaApiKey: String = ""
    @State private var isSaving = false
    @State private var showingSaveConfirmation = false
    @State private var showingError = false
    @State private var errorMessage = ""
    @State private var hasGeminiAPIKey: Bool = false
    @State private var hasNanobananaAPIKey: Bool = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    geminiApiKeySection
                } header: {
                    Text("Google Gemini API")
                } footer: {
                    Text("Get your free Google Gemini API key from aistudio.google.com")
                }

                Section {
                    nanobananaApiKeySection
                } header: {
                    Text("nanobanana Integration")
                } footer: {
                    Text("Optional API key for enhanced fashion visualization and styling advice")
                }

                Section {
                    NavigationLink {
                        PrivacySettingsView()
                    } label: {
                        Label("Privacy", systemImage: "hand.raised.fill")
                    }

                    NavigationLink {
                        AboutView()
                    } label: {
                        Label("About", systemImage: "info.circle.fill")
                    }
                }

                Section {
                    Link(destination: URL(string: "https://aistudio.google.com")!) {
                        Label("Get Gemini API Key", systemImage: "link")
                    }

                    Link(destination: URL(string: "https://open-meteo.com")!) {
                        Label("Weather by Open-Meteo", systemImage: "cloud.fill")
                    }
                } header: {
                    Text("Resources")
                }
            }
            .navigationTitle("Settings")
            .onAppear {
                loadAPIKeys()
            }
            .alert("API Key Saved", isPresented: $showingSaveConfirmation) {
                Button("OK", role: .cancel) {}
            }
            .alert("Error", isPresented: $showingError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(errorMessage)
            }
        }
    }

    private var geminiApiKeySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: hasGeminiAPIKey ? "checkmark.circle.fill" : "key.fill")
                    .foregroundColor(hasGeminiAPIKey ? .green : .secondary)

                Text(hasGeminiAPIKey ? "API Key Configured" : "API Key Required")
                    .font(.subheadline)
                    .foregroundColor(hasGeminiAPIKey ? .green : .secondary)
            }

            SecureField("Enter your Gemini API key", text: $geminiApiKey)
                .textFieldStyle(.roundedBorder)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)

            Button {
                saveGeminiAPIKey()
            } label: {
                HStack {
                    if isSaving {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    } else {
                        Text("Save API Key")
                    }
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .disabled(geminiApiKey.isEmpty || isSaving)

            if hasGeminiAPIKey {
                Button(role: .destructive) {
                    deleteGeminiAPIKey()
                } label: {
                    Text("Remove API Key")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            }
        }
    }

    private var nanobananaApiKeySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: hasNanobananaAPIKey ? "checkmark.circle.fill" : "key.fill")
                    .foregroundColor(hasNanobananaAPIKey ? .green : .secondary)

                Text(hasNanobananaAPIKey ? "nanobanana API Connected" : "nanobanana API Optional")
                    .font(.subheadline)
                    .foregroundColor(hasNanobananaAPIKey ? .green : .secondary)
            }

            SecureField("Enter your nanobanana API key (optional)", text: $nanobananaApiKey)
                .textFieldStyle(.roundedBorder)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)

            Button {
                saveNanobananaAPIKey()
            } label: {
                HStack {
                    if isSaving {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    } else {
                        Text("Save nanobanana API Key")
                    }
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .disabled(nanobananaApiKey.isEmpty || isSaving)

            if hasNanobananaAPIKey {
                Button(role: .destructive) {
                    deleteNanobananaAPIKey()
                } label: {
                    Text("Remove nanobanana API Key")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            }

            Text("Enhances product visualization with professional styling advice and brand integration")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.leading)
        }
    }

    private func loadAPIKeys() {
        if KeychainManager.shared.hasGeminiAPIKey() {
            hasGeminiAPIKey = true
        }
        if KeychainManager.shared.hasNanobananaAPIKey() {
            hasNanobananaAPIKey = true
        }
    }

    private func saveGeminiAPIKey() {
        isSaving = true

        do {
            try KeychainManager.shared.saveGeminiAPIKey(geminiApiKey)
            hasGeminiAPIKey = true
            isSaving = false
            showingSaveConfirmation = true
        } catch {
            isSaving = false
            errorMessage = "Failed to save Gemini API key: \(error.localizedDescription)"
            showingError = true
        }
    }

    private func saveNanobananaAPIKey() {
        isSaving = true

        do {
            try KeychainManager.shared.saveNanobananaAPIKey(nanobananaApiKey)
            hasNanobananaAPIKey = true
            isSaving = false
            showingSaveConfirmation = true
        } catch {
            isSaving = false
            errorMessage = "Failed to save nanobanana API key: \(error.localizedDescription)"
            showingError = true
        }
    }

    private func deleteGeminiAPIKey() {
        do {
            try KeychainManager.shared.deleteGeminiAPIKey()
            hasGeminiAPIKey = false
            geminiApiKey = ""
        } catch {
            errorMessage = "Failed to delete Gemini API key: \(error.localizedDescription)"
            showingError = true
        }
    }

    private func deleteNanobananaAPIKey() {
        do {
            try KeychainManager.shared.deleteNanobananaAPIKey()
            hasNanobananaAPIKey = false
            nanobananaApiKey = ""
        } catch {
            errorMessage = "Failed to delete nanobanana API key: \(error.localizedDescription)"
            showingError = true
        }
    }
}

struct PrivacySettingsView: View {
    @State private var analyticsEnabled = true

    var body: some View {
        List {
            Section {
                Toggle("Share Analytics", isOn: $analyticsEnabled)
            } header: {
                Text("Analytics")
            } footer: {
                Text("Help us improve anywear by sharing anonymous usage data")
            }

            Section {
                HStack {
                    Text("Camera Access")
                    Spacer()
                    Text("For taking photos")
                        .foregroundColor(.secondary)
                }

                HStack {
                    Text("Photo Library")
                    Spacer()
                    Text("For selecting photos")
                        .foregroundColor(.secondary)
                }

                HStack {
                    Text("Location Access")
                    Spacer()
                    Text("For weather data")
                        .foregroundColor(.secondary)
                }
            } header: {
                Text("Permissions")
            }
        }
        .navigationTitle("Privacy")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct AboutView: View {
    var body: some View {
        List {
            Section {
                VStack(spacing: 16) {
                    Image(systemName: "sparkles.star")
                        .font(.system(size: 64))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.purple, .pink, .orange],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )

                    Text("anywear")
                        .font(.title.weight(.bold))

                    Text("Version 1.0.0")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical)
            }

            Section {
                Text("anywear uses AI to transform your photos with professional fashion styling. Upload your photo, choose a style, and let AI create your perfect look.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            } header: {
                Text("About")
            }

            Section {
                HStack {
                    Text("Powered by")
                    Spacer()
                    Image(systemName: "sparkles")
                        .foregroundColor(.purple)
                    Text("Google Gemini")
                        .fontWeight(.medium)
                }

                HStack {
                    Text("Weather Data")
                    Spacer()
                    Image(systemName: "cloud.fill")
                        .foregroundColor(.blue)
                    Text("Open-Meteo")
                        .fontWeight(.medium)
                }
            } header: {
                Text("Credits")
            }
        }
        .navigationTitle("About")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    SettingsView()
}
