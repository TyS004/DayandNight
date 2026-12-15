//
//  AnalyzeView.swift
//  dayAndNight
//
//  Created by JB on 12/3/25.
//


import SwiftUI

struct AnalyzeView: View {
    @ObservedObject var viewModel: DaylightViewModel
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    if viewModel.locations.isEmpty {
                        Text("Add locations on the Home tab to see analysis.")
                            .foregroundColor(.gray)
                            .padding(.top, 50)
                    } else {
                        ForEach(viewModel.locations) { location in
                            // Only render if we have data for this location
                            if let dataPoints = viewModel.solarData[location.id], !dataPoints.isEmpty {
                                AnalysisCard(location: location, dataPoints: dataPoints)
                            }
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Analysis")
            .background(Color(UIColor.systemBackground))
        }
    }
}

struct AnalysisCard: View {
    let location: DaylightLocation
    let dataPoints: [DaylightDataPoint]
    
    // Internal struct for this view only
    struct LocalStats {
        let average: Double
        let min: Double
        let max: Double
        let stdDev: Double
    }
    
    private var stats: LocalStats {
        let hours = dataPoints.map { $0.daylightHours }
        
        let sum = hours.reduce(0, +)
        let avg = sum / Double(hours.count)
        let min = hours.min() ?? 0
        let max = hours.max() ?? 0
        
        // Standard Deviation
        let variance = hours.reduce(0) { $0 + pow($1 - avg, 2) } / Double(hours.count)
        let stdDev = sqrt(variance)
        
        return LocalStats(average: avg, min: min, max: max, stdDev: stdDev)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(location.name)
                    .font(.title2)
                    .bold()
                Spacer()
                Circle()
                    .fill(location.color)
                    .frame(width: 12, height: 12)
            }
            
            Divider()
            
            HStack {
                VStack(alignment: .leading) {
                    Text("Average Daylight")
                        .font(.caption)
                        .foregroundColor(.gray)
                    Text("\(String(format: "%.2f", stats.average)) hrs")
                        .font(.headline)
                }
                Spacer()
                VStack(alignment: .trailing) {
                    Text("Seasonal Variance")
                        .font(.caption)
                        .foregroundColor(.gray)
                    Text("±\(String(format: "%.2f", stats.stdDev)) hrs")
                        .font(.headline)
                }
            }
            
            HStack {
                VStack(alignment: .leading) {
                    Text("Shortest Day")
                        .font(.caption)
                        .foregroundColor(.gray)
                    Text("\(String(format: "%.2f", stats.min)) hrs")
                        .font(.subheadline)
                        .foregroundColor(.blue)
                }
                Spacer()
                VStack(alignment: .trailing) {
                    Text("Longest Day")
                        .font(.caption)
                        .foregroundColor(.gray)
                    Text("\(String(format: "%.2f", stats.max)) hrs")
                        .font(.subheadline)
                        .foregroundColor(.orange)
                }
            }
        }
        .padding()
        .background(Color(UIColor.secondarySystemBackground))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
        )
    }
}
