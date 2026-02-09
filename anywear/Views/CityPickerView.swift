//
//  CityPickerView.swift
//  anywear
//
//  Searchable city picker for location selection
//

import SwiftUI

struct CityPickerView: View {
    @ObservedObject var styleViewModel: StyleViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""
    @State private var customLatitude: String = ""
    @State private var customLongitude: String = ""

    private var filteredCities: [Location] {
        if searchText.isEmpty {
            return styleViewModel.popularLocations
        }
        return styleViewModel.popularLocations.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) ||
            $0.country.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Popular Cities") {
                    ForEach(filteredCities) { city in
                        Button {
                            styleViewModel.selectLocation(city)
                            dismiss()
                        } label: {
                            HStack {
                                Image(systemName: "mappin.circle.fill")
                                    .foregroundColor(.red)
                                VStack(alignment: .leading) {
                                    Text(city.name)
                                        .font(.body)
                                        .foregroundColor(.primary)
                                    Text(city.country)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                Spacer()
                                if styleViewModel.selectedLocation?.id == city.id {
                                    Image(systemName: "checkmark")
                                        .foregroundColor(.accentColor)
                                }
                            }
                        }
                    }
                }

                Section("Custom Location") {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Enter coordinates")
                            .font(.caption)
                            .foregroundColor(.secondary)

                        HStack(spacing: 12) {
                            VStack(alignment: .leading) {
                                Text("Latitude")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                TextField("-33.8688", text: $customLatitude)
                                    .textFieldStyle(.roundedBorder)
                                    .keyboardType(.decimalPad)
                            }

                            VStack(alignment: .leading) {
                                Text("Longitude")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                TextField("151.2093", text: $customLongitude)
                                    .textFieldStyle(.roundedBorder)
                                    .keyboardType(.decimalPad)
                            }
                        }

                        Button {
                            addCustomLocation()
                        } label: {
                            Text("Add Location")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(!canAddCustomLocation)
                    }
                    .padding(.vertical, 8)
                }
            }
            .searchable(text: $searchText, prompt: "Search cities")
            .navigationTitle("Select Location")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }

    private var canAddCustomLocation: Bool {
        guard let lat = Double(customLatitude),
              let lon = Double(customLongitude) else {
            return false
        }
        return lat >= -90 && lat <= 90 && lon >= -180 && lon <= 180
    }

    private func addCustomLocation() {
        guard let lat = Double(customLatitude),
              let lon = Double(customLongitude) else {
            return
        }

        let customLocation = Location(
            name: "Custom (\(Int(lat)), \(Int(lon)))",
            latitude: lat,
            longitude: lon,
            country: ""
        )

        styleViewModel.selectLocation(customLocation)
        dismiss()
    }
}

#Preview {
    CityPickerView(styleViewModel: StyleViewModel())
}
