//
//  StyleViewModel.swift
//  anywear
//
//  Manages style selection state
//

import Foundation
import SwiftUI
import Combine

final class StyleViewModel: ObservableObject {
    @Published var selectedStyle: StyleOption?
    @Published var selectedUseCase: UseCaseOption?
    @Published var selectedLocation: Location?
    @Published var selectedDate: Date = Date()
    @Published var weatherData: WeatherData?
    @Published var isLoadingWeather: Bool = false
    @Published var weatherError: String?

    let styles = StyleOption.allStyles
    let useCases = UseCaseOption.allCases
    let popularLocations = Location.popularCities

    private let weatherService = WeatherService.shared
    private var cancellables = Set<AnyCancellable>()

    init() {
        setupDateObserver()
    }

    private func setupDateObserver() {
        $selectedDate
            .dropFirst()
            .debounce(for: .milliseconds(500), scheduler: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.fetchWeatherIfLocationSelected()
            }
            .store(in: &cancellables)
    }

    func selectStyle(_ style: StyleOption) {
        selectedStyle = style
    }

    func selectUseCase(_ useCase: UseCaseOption) {
        selectedUseCase = useCase
    }

    func selectLocation(_ location: Location) {
        selectedLocation = location
        fetchWeather()
    }

    func fetchWeather() {
        guard let location = selectedLocation else { return }

        isLoadingWeather = true
        weatherError = nil

        weatherService.fetchWeather(
            latitude: location.latitude,
            longitude: location.longitude,
            date: selectedDate
        ) { [weak self] result in
            self?.isLoadingWeather = false

            switch result {
            case .success(let data):
                self?.weatherData = data
            case .failure(let error):
                self?.weatherError = error.localizedDescription
            }
        }
    }

    private func fetchWeatherIfLocationSelected() {
        fetchWeather()
    }

    func canProceed() -> Bool {
        return selectedStyle != nil && selectedUseCase != nil
    }

    func resetSelection() {
        selectedStyle = nil
        selectedUseCase = nil
        weatherData = nil
    }
}
