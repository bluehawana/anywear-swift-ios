//
//  StyleSelectionView.swift
//  anywear
//
//  View for selecting style options
//

import SwiftUI

struct StyleSelectionView: View {
    @ObservedObject var styleViewModel: StyleViewModel
    @ObservedObject var photoViewModel: PhotoViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showingUseCaseSelection = false

    private let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                headerSection

                styleGridSection

                if styleViewModel.selectedStyle != nil {
                    continueSection
                }
            }
            .padding()
        }
        .navigationTitle("Choose Style")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: $showingUseCaseSelection) {
            UseCaseSelectionView(
                styleViewModel: styleViewModel,
                photoViewModel: photoViewModel
            )
        }
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Select Your Style")
                .font(.title2)
                .fontWeight(.bold)

            Text("Choose a fashion style that best fits your occasion")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
    }

    private var styleGridSection: some View {
        LazyVGrid(columns: columns, spacing: 16) {
            ForEach(styleViewModel.styles) { style in
                StyleCard(
                    style: style,
                    isSelected: styleViewModel.selectedStyle?.id == style.id
                ) {
                    styleViewModel.selectStyle(style)
                }
            }
        }
    }

    private var continueSection: some View {
        VStack(spacing: 16) {
            Button {
                showingUseCaseSelection = true
            } label: {
                HStack {
                    Text("Continue to Use Case")
                    Image(systemName: "arrow.right")
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.accentColor)
                .foregroundColor(.white)
                .cornerRadius(12)
            }

            Button {
                dismiss()
            } label: {
                Text("Back")
                    .foregroundColor(.secondary)
            }
        }
        .padding(.top)
    }
}

#Preview {
    NavigationStack {
        StyleSelectionView(
            styleViewModel: StyleViewModel(),
            photoViewModel: PhotoViewModel()
        )
    }
}
