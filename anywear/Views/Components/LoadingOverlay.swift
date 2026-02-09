//
//  LoadingOverlay.swift
//  anywear
//
//  Loading overlay component for generation process
//

import SwiftUI

struct LoadingOverlay: View {
    let message: String
    let progress: Double?
    @Binding var isLoading: Bool

    var body: some View {
        if isLoading {
            ZStack {
                Color.black.opacity(0.5)
                    .ignoresSafeArea()

                VStack(spacing: 20) {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(1.5)

                    VStack(spacing: 8) {
                        Text("Creating Your Style")
                            .font(.headline)
                            .foregroundColor(.white)

                        Text(message)
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.8))

                        if let progress = progress {
                            ProgressView(value: progress)
                                .progressViewStyle(LinearProgressViewStyle(tint: .white))
                                .frame(width: 150)
                        }
                    }
                }
                .padding(40)
                .background(Color.secondary.opacity(0.3))
                .cornerRadius(16)
            }
            .transition(.opacity)
        }
    }
}

struct LoadingButton: View {
    let isLoading: Bool
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    Text(title)
                }
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(isLoading ? Color.gray : Color.accentColor)
            .foregroundColor(.white)
            .cornerRadius(12)
        }
        .disabled(isLoading)
    }
}

#Preview {
    ZStack {
        Color.gray.opacity(0.2)
            .ignoresSafeArea()

        LoadingOverlay(
            message: "This may take a moment...",
            progress: nil,
            isLoading: .constant(true)
        )
    }
}
