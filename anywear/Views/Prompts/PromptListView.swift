//
//  PromptListView.swift
//  anywear
//
//  View for browsing and managing prompts
//

import SwiftUI

struct PromptListView: View {
    @State private var customPrompts: [Prompt] = []
    @State private var communityPrompts: [CommunityPrompt] = []
    @State private var selectedSegment = 0 // 0 = Custom, 1 = Community
    @State private var searchText = ""
    @State private var showingPromptBuilder = false
    @State private var showingPromptDetail: Prompt?
    @State private var showingCommunityPromptDetail: CommunityPrompt?

    var filteredCustomPrompts: [Prompt] {
        if searchText.isEmpty {
            return customPrompts
        } else {
            return customPrompts.filter {
                $0.text.localizedCaseInsensitiveContains(searchText) ||
                $0.tags.contains(where: { $0.localizedCaseInsensitiveContains(searchText) }) ||
                $0.category.localizedCaseInsensitiveContains(searchText)
            }
        }
    }

    var filteredCommunityPrompts: [CommunityPrompt] {
        if searchText.isEmpty {
            return communityPrompts
        } else {
            return communityPrompts.filter {
                $0.text.localizedCaseInsensitiveContains(searchText) ||
                $0.tags.contains(where: { $0.localizedCaseInsensitiveContains(searchText) }) ||
                $0.author.localizedCaseInsensitiveContains(searchText) ||
                $0.category.localizedCaseInsensitiveContains(searchText)
            }
        }
    }

    var body: some View {
        NavigationStack {
            VStack {
                // Segmented control
                Picker("Prompt Type", selection: $selectedSegment) {
                    Text("My Prompts").tag(0)
                    Text("Community").tag(1)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)

                // Search bar
                searchSection

                // Prompt list
                promptListSection
            }
            .navigationTitle("Prompts")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingPromptBuilder = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .onAppear {
                loadData()
            }
            .sheet(isPresented: $showingPromptBuilder) {
                PromptBuilderView()
            }
        }
    }

    private var searchSection: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)

            TextField("Search prompts...", text: $searchText)
                .textFieldStyle(.roundedBorder)

            if !searchText.isEmpty {
                Button {
                    searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(.horizontal)
    }

    private var promptListSection: some View {
        Group {
            if selectedSegment == 0 {
                customPromptsList
            } else {
                communityPromptsList
            }
        }
    }

    private var customPromptsList: some View {
        List(filteredCustomPrompts) { prompt in
            CustomPromptRow(prompt: prompt) {
                showingPromptDetail = prompt
            }
        }
        .listStyle(.insetGrouped)
    }

    private var communityPromptsList: some View {
        List(filteredCommunityPrompts) { prompt in
            CommunityPromptRow(prompt: prompt) {
                showingCommunityPromptDetail = prompt
            }
        }
        .listStyle(.insetGrouped)
    }

    private func loadData() {
        customPrompts = PromptService.shared.getAllPrompts()
        communityPrompts = PromptService.shared.getAllCommunityPrompts()
    }
}

struct CustomPromptRow: View {
    let prompt: Prompt
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Image(systemName: prompt.icon)
                            .foregroundColor(.accentColor)
                            .font(.caption)

                        Text(prompt.categoryName)
                            .font(.caption)
                            .foregroundColor(.secondary)

                        Spacer()

                        if prompt.isFavorite {
                            Image(systemName: "heart.fill")
                                .font(.caption)
                                .foregroundColor(.red)
                        }

                        Image(systemName: "arrow.triangle.2.circlepath")
                            .font(.caption)
                            .foregroundColor(.secondary)

                        Text("\(prompt.usageCount)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }

                    Text(prompt.text)
                        .font(.subheadline)
                        .lineLimit(2)
                        .foregroundColor(.primary)
                }

                Image(systemName: "chevron.right")
                    .foregroundColor(.secondary)
            }
        }
        .buttonStyle(.plain)
    }
}

struct CommunityPromptRow: View {
    let prompt: CommunityPrompt
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(prompt.author)
                            .font(.caption)
                            .foregroundColor(.accentColor)

                        Spacer()

                        Image(systemName: "heart.fill")
                            .font(.caption)
                            .foregroundColor(.secondary)

                        Text("\(prompt.likes)")
                            .font(.caption)
                            .foregroundColor(.secondary)

                        Image(systemName: "bubble.right.fill")
                            .font(.caption)
                            .foregroundColor(.secondary)

                        Text("\(prompt.comments.count)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }

                    Text(prompt.text)
                        .font(.subheadline)
                        .lineLimit(2)
                        .foregroundColor(.primary)

                    HStack {
                        Image(systemName: "tag.fill")
                            .font(.caption)
                            .foregroundColor(.secondary)

                        Text(prompt.categoryName)
                            .font(.caption)
                            .foregroundColor(.secondary)

                        Spacer()
                    }
                    .padding(.top, 2)
                }

                Image(systemName: "chevron.right")
                    .foregroundColor(.secondary)
            }
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    NavigationStack {
        PromptListView()
    }
}