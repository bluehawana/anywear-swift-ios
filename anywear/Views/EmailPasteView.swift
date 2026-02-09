//
//  EmailPasteView.swift
//  anywear
//
//  View for pasting email content to visualize products from promotional emails
//

import SwiftUI

struct EmailPasteView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var emailSubject = ""
    @State private var emailBody = ""
    @State private var showError = false
    @State private var errorMessage = ""

    var onSubmit: (String, String) -> Void

    var isValid: Bool {
        !emailSubject.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !emailBody.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    headerSection

                    emailInputSection
                }
                .padding()
            }
            .navigationTitle("Paste Email Content")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button("Process") {
                        validateAndSubmit()
                    }
                    .disabled(!isValid)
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
            Image(systemName: "envelope.fill")
                .font(.largeTitle)
                .foregroundColor(.accentColor)

            Text("Visualize Products from Email")
                .font(.title2)
                .fontWeight(.bold)

            Text("Paste the subject and content of a promotional email to visualize products on yourself")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.bottom)
    }

    private var emailInputSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Email Subject")
                    .font(.headline)

                TextField("Enter email subject", text: $emailSubject)
                    .textFieldStyle(.roundedBorder)
                    .autocapitalization(.sentences)
            }

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Email Body")
                        .font(.headline)

                    Spacer()

                    Text("\(emailBody.count)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                TextEditor(text: $emailBody)
                    .frame(height: 200)
                    .padding(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.secondary.opacity(0.2), lineWidth: 1)
                    )
                    .autocapitalization(.sentences)

                Text("Paste the content of your promotional email here. We'll extract product information like coats, suits, and jeans to visualize on your photos.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            InfoBoxView(
                icon: "info.circle",
                title: "How It Works",
                message: "We'll analyze your email content to identify products like coats, suits, and jeans. Then you can visualize them on your photos. Perfect for seeing how promotional items would look on you!"
            )
        }
    }

    private func validateAndSubmit() {
        let subject = emailSubject.trimmingCharacters(in: .whitespacesAndNewlines)
        let body = emailBody.trimmingCharacters(in: .whitespacesAndNewlines)

        if subject.isEmpty {
            errorMessage = "Please enter the email subject"
            showError = true
            return
        }

        if body.isEmpty {
            errorMessage = "Please paste the email body content"
            showError = true
            return
        }

        onSubmit(subject, body)
        dismiss()
    }
}

struct InfoBoxView: View {
    let icon: String
    let title: String
    let message: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.blue)
                .font(.title3)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)

                Text(message)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
}

#Preview {
    EmailPasteView { _, _ in }
}