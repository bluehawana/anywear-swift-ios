//
//  LocationDateView.swift
//  anywear
//
//  View for selecting location and date for weather-aware styling
//

import SwiftUI

struct LocationDateView: View {
    @ObservedObject var styleViewModel: StyleViewModel
    @State private var customLocationName = ""
    @State private var showingResult = false
    @State private var showingCityPicker = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                headerSection

                dateSection

                locationSection

                weatherPreviewSection

                generateButton
            }
            .padding()
        }
        .navigationTitle("Location & Date")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: $showingResult) {
            ResultView(
                photoViewModel: PhotoViewModel(),
                styleViewModel: styleViewModel
            )
        }
        .sheet(isPresented: $showingCityPicker) {
            CityPickerView(styleViewModel: styleViewModel)
        }
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Weather-Aware Styling")
                .font(.title2)
                .fontWeight(.bold)

            Text("Enter your location and date to get personalized weather-based styling recommendations")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
    }

    private var dateSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("When?", systemImage: "calendar")
                .font(.headline)

            DatePicker(
                "Select Date",
                selection: $styleViewModel.selectedDate,
                in: Date()...,
                displayedComponents: .date
            )
            .datePickerStyle(.graphical)
            .environment(\.locale, Locale(identifier: "en"))
        }
        .padding()
        .background(Color.secondary.opacity(0.1))
        .cornerRadius(12)
    }

    private var locationSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Where?", systemImage: "location.fill")
                .font(.headline)

            if let selectedLocation = styleViewModel.selectedLocation {
                HStack {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)

                    Text(selectedLocation.displayName)
                        .font(.subheadline)

                    Spacer()

                    Button("Change") {
                        showingCityPicker = true
                    }
                    .font(.subheadline)
                }
                .padding()
                .background(Color.green.opacity(0.1))
                .cornerRadius(8)
            } else {
                Button {
                    showingCityPicker = true
                } label: {
                    HStack {
                        Image(systemName: "magnifyingglass")
                        Text("Search for a city")
                            .foregroundColor(.secondary)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    .background(Color.secondary.opacity(0.1))
                    .cornerRadius(8)
                }
                .buttonStyle(.plain)
            }

            popularCitiesSection
        }
    }

    private var popularCitiesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Popular Cities")
                .font(.subheadline)
                .foregroundColor(.secondary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(styleViewModel.popularLocations) { location in
                        Button {
                            styleViewModel.selectLocation(location)
                        } label: {
                            Text(location.name)
                                .font(.caption)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(Color.secondary.opacity(0.1))
                                .cornerRadius(20)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private var weatherPreviewSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Weather Preview", systemImage: "cloud.sun.fill")
                .font(.headline)

            if styleViewModel.isLoadingWeather {
                HStack {
                    ProgressView()
                    Text("Fetching weather data...")
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding()
            } else if let weatherData = styleViewModel.weatherData {
                WeatherInfoCard(weatherData: weatherData, date: styleViewModel.selectedDate)
            } else if let error = styleViewModel.weatherError {
                HStack {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(.orange)
                    Text(error)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding()
            } else {
                HStack {
                    Image(systemName: "info.circle")
                        .foregroundColor(.secondary)
                    Text("Select a location to see weather forecast")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding()
            }
        }
        .padding()
        .background(Color.secondary.opacity(0.1))
        .cornerRadius(12)
    }

    private var generateButton: some View {
        Button {
            showingResult = true
        } label: {
            HStack {
                if styleViewModel.isLoadingWeather {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    Image(systemName: "sparkles")
                    Text("Generate Styled Photo")
                }
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.accentColor)
            .foregroundColor(.white)
            .cornerRadius(12)
        }
        .disabled(!canGenerate)
    }

    private var canGenerate: Bool {
        styleViewModel.selectedStyle != nil && styleViewModel.selectedUseCase != nil
    }
}

struct WeatherInfoCard: View {
    let weatherData: WeatherData
    let date: Date

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(date, style: .date)
                    .font(.subheadline.weight(.medium))
                Spacer()
                if let temp = weatherData.temperature(for: date) {
                    Text(temp)
                        .font(.title2.weight(.bold))
                }
            }

            if let description = weatherData.weatherDescription(for: date) {
                HStack {
                    Image(systemName: weatherIcon(for: description))
                    Text(description)
                        .font(.caption)
                }
                .foregroundColor(.secondary)
            }

            if let modifier = weatherData.weatherModifier() {
                HStack {
                    Image(systemName: "lightbulb.fill")
                        .foregroundColor(.yellow)
                    Text(modifier)
                        .font(.caption)
                }
            }
        }
        .padding()
        .background(Color.accentColor.opacity(0.1))
        .cornerRadius(8)
    }

    private func weatherIcon(for description: String) -> String {
        switch description.lowercased() {
        case let x where x.contains("clear"):
            return "sun.max.fill"
        case let x where x.contains("cloud"):
            return "cloud.fill"
        case let x where x.contains("rain"):
            return "cloud.rain.fill"
        case let x where x.contains("snow"):
            return "snowflake"
        case let x where x.contains("thunder"):
            return "cloud.bolt.fill"
        case let x where x.contains("fog"):
            return "cloud.fog.fill"
        default:
            return "cloud.fill"
        }
    }
}

#Preview {
    NavigationStack {
        LocationDateView(styleViewModel: StyleViewModel())
    }
}
