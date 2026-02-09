//
//  CommunityHubView.swift
//  anywear
//
//  Community hub for the Nanobanana prompt sharing system
//

import SwiftUI

struct CommunityHubView: View {
    @State private var communityPrompts: [CommunityPrompt] = []
    @State private var selectedCategory = "All"
    @State private var categories: [String] = ["All"]
    @State private var searchText = ""
    @State private var showingCreatePrompt = false
    @State private var showingPromptDetail: CommunityPrompt?

    var filteredPrompts: [CommunityPrompt] {
        var result = communityPrompts

        if selectedCategory != "All" {
            result = result.filter { $0.category == selectedCategory }
        }

        if !searchText.isEmpty {
            result = result.filter {
                $0.text.localizedCaseInsensitiveContains(searchText) ||
                $0.author.localizedCaseInsensitiveContains(searchText) ||
                $0.tags.contains(where: { $0.localizedCaseInsensitiveContains(searchText) })
            }
        }

        return result.sorted { $0.likes > $1.likes }
    }

    var body: some View {
        NavigationStack {
            VStack {
                // Search and filter
                searchAndFilterSection

                // Prompts list
                promptsListSection
            }
            .navigationTitle("Nanobanana Community")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingCreatePrompt = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .onAppear {
                loadData()
            }
            .sheet(isPresented: $showingCreatePrompt) {
                CommunityPromptBuilderView()
            }
        }
    }

    private var searchAndFilterSection: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)

                TextField("Search community prompts...", text: $searchText)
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

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    CategoryChip(title: "All", isSelected: selectedCategory == "All") {
                        selectedCategory = "All"
                    }

                    ForEach(categories.filter { $0 != "All" }, id: \.self) { category in
                        CategoryChip(title: category, isSelected: selectedCategory == category) {
                            selectedCategory = category
                        }
                    }
                }
                .padding(.horizontal, 1)
            }
        }
        .padding(.horizontal)
    }

    private var promptsListSection: some View {
        List(filteredPrompts) { prompt in
            CommunityPromptCard(prompt: prompt) {
                showingPromptDetail = prompt
            }
        }
        .listStyle(.insetGrouped)
    }

    private func loadData() {
        communityPrompts = PromptService.shared.getAllCommunityPrompts()

        // Extract unique categories
        let uniqueCategories = Array(Set(communityPrompts.map { $0.category }))
        categories = ["All"] + uniqueCategories.sorted()
    }
}

struct CommunityPromptCard: View {
    let prompt: CommunityPrompt
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 12) {
                // Author and stats
                HStack {
                    HStack(spacing: 4) {
                        Image(systemName: "person.fill")
                            .font(.caption)
                        Text(prompt.author)
                            .font(.subheadline)
                            .fontWeight(.medium)
                    }

                    Spacer()

                    HStack(spacing: 4) {
                        Image(systemName: "heart.fill")
                            .font(.caption)
                            .foregroundColor(.pink)
                        Text("\(prompt.likes)")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }

                    HStack(spacing: 4) {
                        Image(systemName: "bubble.right.fill")
                            .font(.caption)
                        Text("\(prompt.comments.count)")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }

                // Prompt text
                Text(prompt.text)
                    .font(.subheadline)
                    .lineLimit(3)

                // Tags and category
                HStack {
                    HStack(spacing: 4) {
                        Image(systemName: "tag.fill")
                            .font(.caption)
                        Text(prompt.category)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }

                    Spacer()

                    // Tags preview
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(prompt.tags.prefix(3), id: \.self) { tag in
                                Text(tag)
                                    .font(.caption2)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(Color.accentColor.opacity(0.1))
                                    .foregroundColor(.accentColor)
                                    .cornerRadius(4)
                            }
                        }
                    }
                }
                .padding(.top, 4)

                // Footer
                HStack {
                    Text(prompt.createdAt, style: .date)
                        .font(.caption)
                        .foregroundColor(.secondary)

                    Spacer()

                    Image(systemName: "chevron.right")
                        .foregroundColor(.secondary)
                }
            }
            .padding(.vertical, 4)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    NavigationStack {
        CommunityHubView()
    }
}