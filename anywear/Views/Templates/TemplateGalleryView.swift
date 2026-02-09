//
//  TemplateGalleryView.swift
//  anywear
//
//  Template gallery view for browsing and selecting templates
//

import SwiftUI

struct TemplateGalleryView: View {
    @State private var templates: [Template] = []
    @State private var categories: [String] = []
    @State private var selectedCategory: String = "All"
    @State private var searchText = ""
    @State private var showingTemplateDetail: Template?

    var filteredTemplates: [Template] {
        var result = templates

        if selectedCategory != "All" {
            result = result.filter { $0.category == selectedCategory }
        }

        if !searchText.isEmpty {
            result = result.filter {
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                $0.description.localizedCaseInsensitiveContains(searchText) ||
                $0.tags.contains(where: { $0.localizedCaseInsensitiveContains(searchText) })
            }
        }

        return result
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Category filter
                    categoryFilterSection

                    // Template grid
                    templateGridSection
                }
                .padding()
            }
            .navigationTitle("Templates")
            .navigationBarTitleDisplayMode(.large)
            .searchable(text: $searchText, prompt: "Search templates...")
            .onAppear {
                loadData()
            }
            .sheet(item: $showingTemplateDetail) { template in
                TemplateDetailView(template: template)
            }
        }
    }

    private var categoryFilterSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                CategoryChip(title: "All", isSelected: selectedCategory == "All") {
                    selectedCategory = "All"
                }

                ForEach(categories, id: \.self) { category in
                    CategoryChip(title: category, isSelected: selectedCategory == category) {
                        selectedCategory = category
                    }
                }
            }
            .padding(.horizontal, 1)
        }
    }

    private var templateGridSection: some View {
        LazyVGrid(columns: [
            GridItem(.flexible(), spacing: 16),
            GridItem(.flexible(), spacing: 16)
        ], spacing: 16) {
            ForEach(filteredTemplates) { template in
                TemplateCard(template: template) {
                    showingTemplateDetail = template
                }
                .aspectRatio(1.0, contentMode: .fit)
            }
        }
    }

    private func loadData() {
        templates = TemplateService.shared.getAllTemplates()
        categories = ["All"] + TemplateService.shared.getCategoryNames()
    }
}

struct CategoryChip: View {
    let title: String
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            Text(title)
                .font(.subheadline)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? Color.accentColor : Color(.secondarySystemBackground))
                .foregroundColor(isSelected ? .white : .primary)
                .cornerRadius(20)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    NavigationStack {
        TemplateGalleryView()
    }
}