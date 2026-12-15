//
//  Models.swift
//  dayAndNight
//
//  Created by JB on 12/3/25.
//

import Foundation
import SwiftUI

// Constants
let APP_COLORS: [Color] = [
    Color(hex: "FFD700"), // Gold
    Color(hex: "FF6B6B"), // Red
    Color(hex: "4ECDC4"), // Teal
    Color(hex: "95E1D3"), // Mint
    Color(hex: "F38181"), // Pink
    Color(hex: "AA96DA"), // Purple
    Color(hex: "FCBAD3"), // Light Pink
    Color(hex: "A8D8EA"), // Sky Blue
    Color(hex: "FFE66D"), // Yellow
    Color(hex: "C7CEEA")  // Lavender
]

// Data Models

struct Location: Identifiable, Equatable {
    let id: Int64
    let name: String
    let lat: Double
    let lng: Double
    let color: Color
    
    // Helper to guess the timezone based on longitude (Earth rotates 15°/hour)
    // This makes the times look correct (e.g. 6 AM) instead of showing UTC (1 PM)
    var estimatedTimeZone: TimeZone {
        let seconds = Int(lng / 15.0 * 3600.0)
        return TimeZone(secondsFromGMT: seconds) ?? .current
    }
}

struct GeocodeResult: Decodable, Identifiable {
    var id: String { "\(display_name)-\(lat)-\(lon)" }
    let lat: String
    let lon: String
    let display_name: String
}

struct DailySolarData: Identifiable {
    var id: Int { dayOfYear }
    let dayOfYear: Int
    let date: Date
    let sunrise: Date
    let sunset: Date
    let daylightHours: Double
}

struct LocationAnalysis: Identifiable {
    let id: Int64
    let name: String
    let color: Color
    let mean: Double
    let min: Double
    let max: Double
    let range: Double
    let stability: Double
    let hemisphere: String
}

// Solar Calculation Logic
struct SunCalc {
    static func getTimes(date: Date, lat: Double, lng: Double) -> (sunrise: Date, sunset: Date) {
        // Use UTC calendar for calculations.

        var calendar = Calendar.current
        calendar.timeZone = TimeZone(identifier: "UTC")!
        
        let dayOfYear = Double(calendar.ordinality(of: .day, in: .year, for: date) ?? 1)
        
        let rad = Double.pi / 180.0
        let deg = 180.0 / Double.pi
        
        // Solar declination (Sunrise Equation)
        let B = (360.0 / 365.0) * (dayOfYear - 81.0) * rad
        let equationOfTime = 9.87 * sin(2 * B) - 7.53 * cos(B) - 1.5 * sin(B)
        let declination = 23.45 * sin(B)
        
        let hourAngleCos = -tan(lat * rad) * tan(declination * rad)
        
        var hourAngle = 0.0
        if hourAngleCos >= 1.0 { hourAngle = 0.0 }
        else if hourAngleCos <= -1.0 { hourAngle = 180.0 }
        else { hourAngle = acos(hourAngleCos) * deg }
        
        // Results in UTC minutes from midnight
        let timeOffset = 4.0 * lng - equationOfTime
        let sunriseMinutes = 720.0 - 4.0 * hourAngle - timeOffset
        let sunsetMinutes = 720.0 + 4.0 * hourAngle - timeOffset
        
        let startOfDay = calendar.startOfDay(for: date)
        
        let sunrise = startOfDay.addingTimeInterval(sunriseMinutes * 60)
        let sunset = startOfDay.addingTimeInterval(sunsetMinutes * 60)
        
        return (sunrise, sunset)
    }
}

// Simple Hex Color extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default: (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(.sRGB, red: Double(r) / 255, green: Double(g) / 255, blue: Double(b) / 255, opacity: Double(a) / 255)
    }
}
