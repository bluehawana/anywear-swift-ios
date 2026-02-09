//
//  VacationPlannerView.swift
//  anywear
//
//  View for planning vacation styling recommendations
//

import SwiftUI

struct VacationPlannerView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var photoViewModel: PhotoViewModel
    @State private var destination: Location = Location.popularCities[0]
    @State private var startDate = Date()
    @State private var endDate = Calendar.current.date(byAdding: .day, value: 7, to: Date()) ?? Date()
    @State private var purpose: VacationPurpose = .leisure
    @State private var selectedActivities: Set<ActivityType> = []
    @State private var accommodation: AccommodationType = .hotel
    @State private var stylePreference: StylePreference = .casual
    @State private var showingResults = false
    @State private var recommendations: [OutfitRecommendation] = []
    @State private var isLoading = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    headerSection

                    destinationSection

                    datesSection

                    purposeSection

                    activitiesSection

                    accommodationSection

                    styleSection

                    actionButtonSection
                }
                .padding()
            }
            .navigationTitle("Plan Your Trip")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .alert("Error", isPresented: Binding<Bool>(
                get: { errorMessage != nil },
                set: { if !$0 { errorMessage = nil } }
            )) {
                Button("OK") { }
            } message: {
                Text(errorMessage ?? "An unknown error occurred")
            }
            .sheet(isPresented: $showingResults) {
                VacationResultsView(
                    recommendations: recommendations,
                    photoViewModel: photoViewModel
                )
            }
        }
    }

    private var headerSection: some View {
        VStack(spacing: 16) {
            Image(systemName: "airplane")
                .font(.largeTitle)
                .foregroundColor(.accentColor)

            Text("Vacation Styling Planner")
                .font(.title2)
                .fontWeight(.bold)

            Text("Get personalized outfit recommendations for your upcoming trip")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.bottom)
    }

    private var destinationSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Destination")
                .font(.headline)

            Menu {
                ForEach(Location.popularCities, id: \.name) { city in
                    Button(city.displayName) {
                        destination = city
                    }
                }
            } label: {
                HStack {
                    Text(destination.displayName)
                    Spacer()
                    Image(systemName: "chevron.down")
                }
                .padding()
                .background(Color(.secondarySystemBackground))
                .cornerRadius(12)
            }
        }
    }

    private var datesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Travel Dates")
                .font(.headline)

            VStack(spacing: 16) {
                DatePicker("Departure", selection: $startDate, displayedComponents: .date)
                    .datePickerStyle(.compact)

                DatePicker("Return", selection: $endDate, displayedComponents: .date)
                    .datePickerStyle(.compact)
            }
        }
    }

    private var purposeSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Trip Purpose")
                .font(.headline)

            Picker("Purpose", selection: $purpose) {
                ForEach(VacationPurpose.allCases, id: \.self) { purposeOption in
                    Text(purposeOption.rawValue)
                }
            }
            .pickerStyle(.segmented)
        }
    }

    private var activitiesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Planned Activities")
                .font(.headline)

            Text("Select all activities you plan to do")
                .font(.caption)
                .foregroundColor(.secondary)

            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                ForEach(ActivityType.allCases, id: \.self) { activity in
                    ActivityChip(
                        activity: activity,
                        isSelected: selectedActivities.contains(activity)
                    ) {
                        toggleActivity(activity)
                    }
                }
            }
        }
    }

    private var accommodationSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Accommodation Type")
                .font(.headline)

            Picker("Accommodation", selection: $accommodation) {
                ForEach(AccommodationType.allCases, id: \.self) { type in
                    Text(type.rawValue)
                }
            }
            .pickerStyle(.menu)
        }
    }

    private var styleSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Preferred Style")
                .font(.headline)

            Picker("Style", selection: $stylePreference) {
                ForEach(StylePreference.allCases, id: \.self) { style in
                    Text(style.rawValue)
                }
            }
            .pickerStyle(.segmented)
        }
    }

    private var actionButtonSection: some View {
        VStack {
            Button {
                generateRecommendations()
            } label: {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    Text("Generate Recommendations")
                        .font(.subheadline.weight(.medium))
                }
            }
            .buttonStyle(.borderedProminent)
            .disabled(isLoading || photoViewModel.capturedPhoto == nil)
            .frame(maxWidth: .infinity)
            .padding()

            if photoViewModel.capturedPhoto == nil {
                Text("Please capture or select a photo first")
                    .font(.caption)
                    .foregroundColor(.red)
            }
        }
    }

    private func toggleActivity(_ activity: ActivityType) {
        if selectedActivities.contains(activity) {
            selectedActivities.remove(activity)
        } else {
            selectedActivities.insert(activity)
        }
    }

    private func generateRecommendations() {
        guard let photo = photoViewModel.capturedPhoto else {
            errorMessage = "Please select a photo first"
            return
        }

        // Validate dates
        if endDate <= startDate {
            errorMessage = "Return date must be after departure date"
            return
        }

        isLoading = true
        errorMessage = nil

        let vacationPlan = VacationPlan(
            destination: destination,
            startDate: startDate,
            endDate: endDate,
            purpose: purpose,
            activities: Array(selectedActivities),
            accommodationType: accommodation,
            preferredStyle: stylePreference
        )

        VacationStylingService.shared.generateVacationRecommendations(
            for: vacationPlan,
            userPhoto: photo.image
        ) { result in
            DispatchQueue.main.async {
                isLoading = false

                switch result {
                case .success(let recs):
                    recommendations = recs
                    showingResults = true
                case .failure(let error):
                    errorMessage = error.localizedDescription
                }
            }
        }
    }
}

struct ActivityChip: View {
    let activity: ActivityType
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 6) {
                Image(systemName: activity.icon)
                    .font(.title3)
                    .foregroundColor(isSelected ? .white : .accentColor)

                Text(activity.rawValue)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(isSelected ? .white : .primary)
                    .multilineTextAlignment(.center)
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 8)
            .frame(maxWidth: .infinity)
            .background(isSelected ? Color.accentColor : Color(.secondarySystemBackground))
            .cornerRadius(12)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    VacationPlannerView(photoViewModel: PhotoViewModel())
}