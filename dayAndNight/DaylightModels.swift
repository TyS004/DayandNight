//
//  DaylightModels.swift
//  dayAndNight
//
//  Created by JB on 12/9/25.
//



import SwiftUI

struct DaylightDataPoint: Identifiable, Codable {
    var id = UUID()
    let date: Date
    let dayOfYear: Int
    let daylightHours: Double
    let sunrise: Date
    let sunset: Date
}

struct DaylightLocation: Identifiable, Codable, Equatable {
    var id = UUID()
    let name: String
    let lat: Double
    let lng: Double
    let display_name: String
    var color: Color = .blue
    
    enum CodingKeys: String, CodingKey {
        case id, name, lat, lng, display_name
    }
    
    init(id: UUID = UUID(), name: String, lat: Double, lng: Double, display_name: String, color: Color = .blue) {
        self.id = id
        self.name = name
        self.lat = lat
        self.lng = lng
        self.display_name = display_name
        self.color = color
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        lat = try container.decode(Double.self, forKey: .lat)
        lng = try container.decode(Double.self, forKey: .lng)
        display_name = try container.decode(String.self, forKey: .display_name)
        color = .blue
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(name, forKey: .name)
        try container.encode(lat, forKey: .lat)
        try container.encode(lng, forKey: .lng)
        try container.encode(display_name, forKey: .display_name)
    }
    
    static func == (lhs: DaylightLocation, rhs: DaylightLocation) -> Bool {
        return lhs.id == rhs.id
    }
}

struct LocationStats {
    let average: Double
    let min: Double
    let max: Double
    let stdDev: Double
}

func calculateStats(for location: DaylightLocation) -> LocationStats {

    var hours: [Double] = []
    let amplitude = abs(location.lat) / 8.0
    let refractionOffset = 0.15 // Fixes the 12.00 average bug
    
    for day in 1...365 {
        let normalizedDay = Double(day) / 365.0
        let phaseShift = location.lat >= 0 ? 0.21 : 0.71
        let variation = amplitude * sin((normalizedDay - phaseShift) * 2 * .pi)
        let h = 12.0 + refractionOffset + variation
        hours.append(h)
    }
    
    guard !hours.isEmpty else { return LocationStats(average: 0, min: 0, max: 0, stdDev: 0) }
    
    let sum = hours.reduce(0, +)
    let avg = sum / Double(hours.count)
    let min = hours.min() ?? 0
    let max = hours.max() ?? 0
    
    let variance = hours.reduce(0) { $0 + pow($1 - avg, 2) } / Double(hours.count)
    let stdDev = sqrt(variance)
    
    return LocationStats(average: avg, min: min, max: max, stdDev: stdDev)
}
