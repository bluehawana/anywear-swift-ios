//
//  CommunityPromptBuilderView.swift
//  anywear
//
//  View for creating community prompts in the Nanobanana system
//

import SwiftUI

struct CommunityPromptBuilderView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var promptText = ""
    @State private var selectedCategory = Prompt.Category.general.rawValue
    @State private var tags = ""
    @State private var authorName = ""
    @State private var showingSuccess = false
    @FocusState private var isTextFieldFocused: Bool

    var isValid: Bool {
        !promptText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !authorName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    headerSection

                    authorSection

                    promptInputSection

                    categorySelectionSection

                    tagsSection

                    communityGuidelinesSection

                    publishButtonSection
                }
                .padding()
            }
            .navigationTitle("Share Prompt")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .keyboard) {
                    Spacer()

                    Button("Done") {
                        isTextFieldFocused = false
                    }
                }
            }
            .alert("Prompt Published!", isPresented: $showingSuccess) {
                Button("OK") {
                    dismiss()
                }
            } message: {
                Text("Your prompt has been shared with the Nanobanana community!")
            }
        }
    }

    private var headerSection: some View {
        VStack(spacing: 8) {
            Image(systemName: "person.2.fill")
                .font(.largeTitle)
                .foregroundColor(.accentColor)

            Text("Share with Community")
                .font(.title2)
                .fontWeight(.bold)

            Text("Contribute to the Nanobanana creative community")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.bottom)
    }

    private var authorSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Your Name")
                .font(.headline)

            TextField("Enter your community name", text: $authorName)
                .textFieldStyle(.roundedBorder)

            Text("This will be displayed publicly with your prompt")
                .font(.caption)
                .foregroundColor(.secondary)
        }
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
                .frame(height: 150)
                .padding(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.secondary.opacity(0.2), lineWidth: 1)
                )

            Text("Describe what you want others to create. Be creative and inspiring!")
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

            Text("Help others discover your prompt (e.g., fantasy, portrait, cyberpunk)")
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }

    private var communityGuidelinesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Community Guidelines")
                .font(.headline)

            VStack(spacing: 12) {
                guidelineRow(icon: "hand.thumbsup.fill", color: .green, text: "Be respectful and constructive")
                guidelineRow(icon: "lightbulb.fill", color: .yellow, text: "Share creative and inspiring prompts")
                guidelineRow(icon: "eye.slash.fill", color: .red, text: "No offensive or inappropriate content")
                guidelineRow(icon: "heart.fill", color: .pink, text: "Support and encourage other creators")
            }
            .padding()
            .background(Color(.secondarySystemBackground))
            .cornerRadius(12)
        }
    }

    private func guidelineRow(icon: String, color: Color, text: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(color)

            Text(text)
                .font(.subheadline)
                .foregroundColor(.primary)

            Spacer()
        }
    }

    private var publishButtonSection: some View {
        Button {
            publishPrompt()
        } label: {
            HStack {
                Image(systemName: "paperplane.fill")
                Text("Publish to Community")
            }
            .frame(maxWidth: .infinity)
            .padding()
        }
        .buttonStyle(.borderedProminent)
        .disabled(!isValid)
    }

    private func publishPrompt() {
        let tagArray = tags.split(separator: ",").map {
            $0.trimmingCharacters(in: .whitespacesAndNewlines)
        }.filter { !$0.isEmpty }

        let newPrompt = PromptService.shared.createCommunityPrompt(
            text: promptText.trimmingCharacters(in: .whitespacesAndNewlines),
            author: authorName.trimmingCharacters(in: .whitespacesAndNewlines),
            tags: tagArray,
            category: selectedCategory
        )

        // Save to repository
        PromptService.shared.saveCommunityPrompt(newPrompt)

        showingSuccess = true
    }
}

#Preview {
    CommunityPromptBuilderView()
}