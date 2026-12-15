//
//  HomeView.swift
//  dayAndNight
//
//  Created by JB on 12/3/25.
//

import SwiftUI

struct HomeView: View {
    @Binding var locations: [DaylightLocation]
    @State private var searchText = ""
    @State private var isFetching = false
    @State private var selectedLocation: DaylightLocation?
    
    var body: some View {
        NavigationView {
            VStack {
                HStack {
                    TextField("Enter City (e.g. London)", text: $searchText)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .padding(.leading)
                    
                    Button(action: addLocation) {
                        if isFetching {
                            ProgressView()
                        } else {
                            Image(systemName: "plus.circle.fill")
                                .font(.title2)
                        }
                    }
                    .padding(.trailing)
                    .disabled(searchText.isEmpty || isFetching)
                }
                .padding(.vertical)
                
                ScrollView {
                    LazyVStack(spacing: 15) {
                        if locations.isEmpty {
                            Text("No locations added yet.")
                                .foregroundColor(.gray)
                                .padding(.top, 50)
                        }
                        
                        ForEach(locations) { loc in
                            LocationCard(location: loc, onDelete: {
                                if let idx = locations.firstIndex(of: loc) {
                                    locations.remove(at: idx)
                                }
                            })
                            .onTapGesture {
                                selectedLocation = loc
                            }
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Daylight Tracker")
            .sheet(item: $selectedLocation) { loc in
                LocationDetailView(location: loc)
            }
        }
    }
    
    func addLocation() {
        guard !searchText.isEmpty else { return }
        isFetching = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            let newLoc = MockDataService.generateMockLocation(name: searchText)
            self.locations.append(newLoc)
            self.searchText = ""
            self.isFetching = false
        }
    }
}

struct LocationCard: View {
    let location: DaylightLocation
    let onDelete: () -> Void
    
    var body: some View {
        ZStack(alignment: .topTrailing) {
            HStack {
                Image(systemName: "sun.max.fill")
                    .foregroundColor(location.color)
                    .font(.largeTitle)
                
                VStack(alignment: .leading) {
                    Text(location.name)
                        .font(.headline)
                    Text("Lat: \(String(format: "%.2f", location.lat)), Lon: \(String(format: "%.2f", location.lng))")
                        .font(.caption)
                        .foregroundColor(.gray)
                    Text("Tap for maps & info")
                        .font(.caption2)
                        .foregroundColor(.blue)
                }
                Spacer()
            }
            .padding()
            .background(Color(UIColor.secondarySystemBackground))
            .cornerRadius(12)
            
            Button(action: onDelete) {
                Image(systemName: "xmark.circle.fill")
                    .foregroundColor(.gray)
                    .padding(8)
            }
        }
    }
}

struct MockDataService {
    static func generateMockLocation(name: String) -> DaylightLocation {
        let lat = Double.random(in: 30...60)
        
        return DaylightLocation(
            name: name,
            lat: lat,
            lng: Double.random(in: -100...100),
            display_name: "\(name), Mock Country",
            color: .blue
        )
    }
}
