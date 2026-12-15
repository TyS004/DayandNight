//
//  DaylightViewModel.swift
//  dayAndNight
//
//  Created by JB on 12/3/25.
//


import SwiftUI
import Combine

class DaylightViewModel: ObservableObject {
    @Published var locations: [DaylightLocation] = []
    @Published var solarData: [UUID: [DaylightDataPoint]] = [:]
    
    @Published var searchQuery = ""
    @Published var isSearching = false
    @Published var searchSuggestions: [DaylightLocation] = []
    @Published var selectedDayIndex: Int? = 180
    
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        $searchQuery
            .debounce(for: .milliseconds(500), scheduler: RunLoop.main)
            .removeDuplicates()
            .sink { [weak self] query in
                self?.performSearch(query: query)
            }
            .store(in: &cancellables)
        
        populateDefaults()
    }
    
    private func populateDefaults() {
        let defaults = [
            DaylightLocation(name: "Orange, CA", lat: 33.7879, lng: -117.8531, display_name: "Orange, California", color: .orange),
            DaylightLocation(name: "Auckland, NZ", lat: -36.8485, lng: 174.7633, display_name: "Auckland, New Zealand", color: .green),
            DaylightLocation(name: "Edinburgh, Scotland", lat: 55.9533, lng: -3.1883, display_name: "Edinburgh, United Kingdom", color: .blue)
        ]
        
        defaults.forEach { loc in
            locations.append(loc)
            generateData(for: loc)
        }
    }
    
    func performSearch(query: String) {
        guard !query.isEmpty else {
            searchSuggestions = []
            return
        }
        isSearching = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.isSearching = false
            self.searchSuggestions = [
                DaylightLocation(name: query, lat: 51.5, lng: -0.1, display_name: "\(query), United Kingdom"),
                DaylightLocation(name: "\(query) City", lat: 40.7, lng: -74.0, display_name: "\(query) City, USA"),
                DaylightLocation(name: "South \(query)", lat: -33.8, lng: 151.2, display_name: "South \(query), Australia")
            ]
        }
    }
    
    func addLocation(from suggestion: DaylightLocation) {
        let colors: [Color] = [.blue, .orange, .green, .red, .purple, .pink]
        var newLocation = suggestion
        
        if newLocation.color == .blue && !locations.isEmpty {
             newLocation.color = colors[locations.count % colors.count]
        }
        
        locations.append(newLocation)
        generateData(for: newLocation)
        
        searchQuery = ""
        searchSuggestions = []
    }
    
    func removeLocation(id: UUID) {
        locations.removeAll { $0.id == id }
        solarData.removeValue(forKey: id)
    }
    
    private func generateData(for location: DaylightLocation) {
        var points: [DaylightDataPoint] = []
        let calendar = Calendar.current
        let year = 2024
        

        let amplitude = abs(location.lat) / 12.0
        
        let organicBias = Double.random(in: -0.05...0.05)
        let refractionOffset = 0.15 + organicBias
        
        let solarNoon = 13.0
        
        for day in 1...365 {
            let normalizedDay = Double(day) / 365.0
            
            // Phase shift
            let phaseShift = location.lat >= 0 ? 0.21 : 0.71
            
            // Curve calculation
            let variation = amplitude * sin((normalizedDay - phaseShift) * 2 * .pi)
            let hours = 12.0 + refractionOffset + variation
            
            let date = calendar.date(from: DateComponents(year: year, day: day)) ?? Date()
            
            // Calculate sunrise/sunset based on the shifted Solar Noon
            let sunriseHour = solarNoon - (hours / 2.0)
            let sunsetHour = solarNoon + (hours / 2.0)
            
            let sunrise = calendar.date(bySettingHour: Int(sunriseHour), minute: Int((sunriseHour.truncatingRemainder(dividingBy: 1)) * 60), second: 0, of: date) ?? date
            let sunset = calendar.date(bySettingHour: Int(sunsetHour), minute: Int((sunsetHour.truncatingRemainder(dividingBy: 1)) * 60), second: 0, of: date) ?? date
            
            points.append(DaylightDataPoint(date: date, dayOfYear: day, daylightHours: hours, sunrise: sunrise, sunset: sunset))
        }
        
        solarData[location.id] = points
    }
}
