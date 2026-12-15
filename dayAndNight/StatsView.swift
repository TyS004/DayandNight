//
//  StatsView.swift
//  dayAndNight
//
//  Created by JB on 12/9/25.
//

import SwiftUI

struct StatsView: View {
    let locations: [DaylightLocation]
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    if locations.isEmpty {
                        Text("Add locations to view statistics")
                            .foregroundColor(.gray)
                            .padding(.top, 50)
                    }
                    
                    ForEach(locations) { loc in
                        let stats = calculateStats(for: loc)
                        
                        VStack(alignment: .leading, spacing: 10) {
                            Text(loc.name)
                                .font(.title3)
                                .bold()
                                .foregroundColor(.blue)
                            
                            Divider()
                            
                            HStack {
                                Text("Avg Daily Hours:")
                                Spacer()
                                Text(String(format: "%.2f", stats.average))
                                    .bold()
                            }
                            
                            HStack {
                                Text("Shortest Day:")
                                Spacer()
                                Text("\(String(format: "%.2f", stats.min)) hrs")
                                    .bold()
                            }
                            
                            HStack {
                                Text("Longest Day:")
                                Spacer()
                                Text("\(String(format: "%.2f", stats.max)) hrs")
                                    .bold()
                            }
                            
                            HStack {
                                Text("Variability (StdDev):")
                                Spacer()
                                Text("±\(String(format: "%.2f", stats.stdDev))")
                                    .bold()
                            }
                        }
                        .padding()
                        .background(Color(UIColor.secondarySystemBackground))
                        .cornerRadius(10)
                        .padding(.horizontal)
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("Statistical Analysis")
        }
    }
}
