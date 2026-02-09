//
//  ProductUrlInputView.swift
//  anywear
//
//  View for entering product URLs to visualize fashion items
//

import SwiftUI

struct ProductUrlInputView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var productUrl = ""
    @State private var selectedOccasion = "Professional"
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var isLoading = false

    var onSubmit: (Product) -> Void

    var isValidUrl: Bool {
        guard !productUrl.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return false }
        return productUrl.hasPrefix("http://") || productUrl.hasPrefix("https://")
    }

    let occasions = ["Professional", "Casual", "Interview", "Party", "Outdoor", "Business Casual"]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    headerSection

                    urlInputSection

                    occasionSection

                    examplesSection
                }
                .padding()
            }
            .navigationTitle("Enter Product URL")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button("Next") {
                        validateAndProcessUrl()
                    }
                    .disabled(!isValidUrl || isLoading)
                }
            }
            .alert("Error", isPresented: $showError) {
                Button("OK") { }
            } message: {
                Text(errorMessage)
            }
        }
    }

    private var headerSection: some View {
        VStack(spacing: 16) {
            Image(systemName: "link")
                .font(.largeTitle)
                .foregroundColor(.accentColor)

            Text("Visualize Fashion Items")
                .font(.title2)
                .fontWeight(.bold)

            Text("Enter the URL of a fashion product to see how it would look on you")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.bottom)
    }

    private var urlInputSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Product URL")
                    .font(.headline)

                TextField("https://www.example.com/product", text: $productUrl)
                    .textFieldStyle(.roundedBorder)
                    .autocapitalization(.none)
                    .keyboardType(.URL)
                    .disableAutocorrection(true)
            }

            if isLoading {
                HStack {
                    ProgressView()
                        .scaleEffect(0.8)
                    Text("Processing product information...")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Spacer()
                }
                .padding()
                .background(Color(.secondarySystemBackground))
                .cornerRadius(12)
            }

            InfoBoxView(
                icon: "info.circle",
                title: "Supported Retailers",
                message: "Works with major fashion retailers like GANT, UNIQLO, Tommy Hilfiger, H&M, and Ralph Lauren. Simply copy and paste the product URL from their website."
            )
        }
    }

    private var occasionSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Occasion")
                .font(.headline)

            Text("Select the occasion to optimize the visualization")
                .font(.caption)
                .foregroundColor(.secondary)

            Picker("Occasion", selection: $selectedOccasion) {
                ForEach(occasions, id: \.self) { occasion in
                    Text(occasion).tag(occasion)
                }
            }
            .pickerStyle(.menu)
            .padding()
            .background(Color(.secondarySystemBackground))
            .cornerRadius(12)
        }
    }

    private var examplesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Examples")
                .font(.headline)

            VStack(spacing: 12) {
                ExampleUrlView(
                    title: "GANT Sweatshirt",
                    url: "https://www.gant.se/shield-sweatshirt-med-rund-hals-black/4201414-5.html"
                ) {
                    productUrl = $0
                }

                ExampleUrlView(
                    title: "UNIQLO Jacket",
                    url: "https://www.uniqlo.com/product/jacket"
                ) {
                    productUrl = $0
                }

                ExampleUrlView(
                    title: "Tommy Hilfiger Shirt",
                    url: "https://www.tommy.com/product/shirt"
                ) {
                    productUrl = $0
                }
            }
        }
    }

    private func validateAndProcessUrl() {
        let trimmedUrl = productUrl.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedUrl.isEmpty else {
            errorMessage = "Please enter a product URL"
            showError = true
            return
        }

        guard trimmedUrl.hasPrefix("http://") || trimmedUrl.hasPrefix("https://") else {
            errorMessage = "Please enter a valid URL starting with http:// or https://"
            showError = true
            return
        }

        processUrl(trimmedUrl)
    }

    private func processUrl(_ url: String) {
        isLoading = true

        // Process the URL asynchronously to avoid blocking UI
        DispatchQueue.global(qos: .userInitiated).async {
            var product = ProductVisualizationService.shared.createProductFromUrl(url)

            // Update the product with the selected occasion
            product = Product(
                name: product.name,
                description: product.description,
                category: product.category,
                tags: product.tags,
                color: product.color,
                material: product.material,
                price: product.price,
                imageUrl: product.imageUrl,
                productUrl: product.productUrl,
                brand: product.brand,
                occasion: selectedOccasion.lowercased(),
                nanobananaId: product.nanobananaId
            )

            DispatchQueue.main.async {
                self.isLoading = false
                self.onSubmit(product)
                self.dismiss()
            }
        }
    }
}

struct ExampleUrlView: View {
    let title: String
    let url: String
    let onTap: (String) -> Void

    var body: some View {
        Button(action: {
            onTap(url)
        }) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.subheadline)
                        .fontWeight(.medium)
                    Text(url)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }

                Spacer()

                Image(systemName: "arrow.right")
                    .font(.caption)
                    .foregroundColor(.accentColor)
            }
            .padding()
            .background(Color(.secondarySystemBackground))
            .cornerRadius(12)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    ProductUrlInputView { _ in }
}