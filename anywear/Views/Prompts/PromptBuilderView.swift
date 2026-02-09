//
//  PromptBuilderView.swift
//  anywear
//
//  View for creating custom prompts
//

import SwiftUI

struct PromptBuilderView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var promptText = ""
    @State private var selectedCategory = Prompt.Category.general.rawValue
    @State private var tags = ""
    @State private var showingSuccess = false
    @FocusState private var isTextFieldFocused: Bool

    var isValid: Bool {
        !promptText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    headerSection

                    promptInputSection

                    categorySelectionSection

                    tagsSection

                    tipsSection

                    saveButtonSection
                }
                .padding()
            }
            .navigationTitle("Create Prompt")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .keyboard) {
                    Spacer()

                    Button("Done") {
                        isTextFieldFocused = false
                    }
                }
            }
            .alert("Prompt Saved!", isPresented: $showingSuccess) {
                Button("OK") {
                    dismiss()
                }
            } message: {
                Text("Your custom prompt has been saved successfully.")
            }
        }
    }

    private var headerSection: some View {
        VStack(spacing: 8) {
            Image(systemName: "text.alignleft")
                .font(.largeTitle)
                .foregroundColor(.accentColor)

            Text("Create Custom Prompt")
                .font(.title2)
                .fontWeight(.bold)

            Text("Describe what you want to create with AI")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.bottom)
    }

    private var promptInputSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Prompt")
                    .font(.headline)

                Spacer()

                Text("\(promptText.count)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            TextEditor(text: $promptText)
                .focused($isTextFieldFocused)
                .frame(height: 120)
                .padding(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.secondary.opacity(0.2), lineWidth: 1)
                )
                .onAppear {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        isTextFieldFocused = true
                    }
                }

            Text("Be descriptive but concise. Include details about style, mood, setting, and subject.")
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }

    private var categorySelectionSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Category")
                .font(.headline)

            Picker("Category", selection: $selectedCategory) {
                ForEach(Prompt.Category.allCases, id: \.self) { category in
                    HStack {
                        Image(systemName: category.icon)
                        Text(category.rawValue)
                    }
                    .tag(category.rawValue)
                }
            }
            .pickerStyle(.menu)
            .padding(.horizontal)
            .padding(.vertical, 8)
            .background(Color(.secondarySystemBackground))
            .cornerRadius(8)
        }
    }

    private var tagsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Tags")
                    .font(.headline)

                Text("(optional)")
                    .font(.headline)
                    .foregroundColor(.secondary)
            }

            TextField("Add tags separated by commas", text: $tags)
                .textFieldStyle(.roundedBorder)

            Text("Tags help you find this prompt later (e.g., portrait, vintage, cyberpunk)")
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }

    private var tipsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Prompt Tips")
                .font(.headline)

            VStack(spacing: 12) {
                tipRow(icon: "lightbulb.fill", color: .yellow, text: "Be specific about style, lighting, and mood")
                tipRow(icon: "camera.fill", color: .blue, text: "Mention camera angles and composition")
                tipRow(icon: "paintbrush.fill", color: .purple, text: "Include artistic references when helpful")
                tipRow(icon: "person.fill", color: .green, text: "Describe subjects and expressions clearly")
            }
            .padding()
            .background(Color(.secondarySystemBackground))
            .cornerRadius(12)
        }
    }

    private func tipRow(icon: String, color: Color, text: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(color)

            Text(text)
                .font(.subheadline)
                .foregroundColor(.primary)

            Spacer()
        }
    }

    private var saveButtonSection: some View {
        Button {
            savePrompt()
        } label: {
            HStack {
                Image(systemName: "square.and.arrow.down")
                Text("Save Prompt")
            }
            .frame(maxWidth: .infinity)
            .padding()
        }
        .buttonStyle(.borderedProminent)
        .disabled(!isValid)
    }

    private func savePrompt() {
        let tagArray = tags.split(separator: ",").map {
            $0.trimmingCharacters(in: .whitespacesAndNewlines)
        }.filter { !$0.isEmpty }

        let newPrompt = PromptService.shared.createPrompt(
            text: promptText.trimmingCharacters(in: .whitespacesAndNewlines),
            category: selectedCategory,
            tags: tagArray
        )

        // Save to repository
        PromptService.shared.savePrompt(newPrompt)

        showingSuccess = true
    }
}

#Preview {
    PromptBuilderView()
}