//
//  LocationDetailView.swift
//  dayAndNight
//
//  Created by JB on 12/3/25.
//

import SwiftUI
import MapKit

struct LocationDetailView: View {
    let location: DaylightLocation
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading) {
                        Text("Coordinates").font(.headline)
                        Text("\(location.lat), \(location.lng)").font(.subheadline).foregroundColor(.gray)
                    }
                    .padding(.horizontal)
                    
                    Divider()
                    
                    VStack(alignment: .leading) {
                        Text("Local View").font(.headline).padding(.horizontal)
                        
                        Map(initialPosition: .region(MKCoordinateRegion(
                            center: CLLocationCoordinate2D(latitude: location.lat, longitude: location.lng),
                            span: MKCoordinateSpan(latitudeDelta: 0.5, longitudeDelta: 0.5)
                        )))
                        .frame(height: 250)
                        .cornerRadius(10)
                        .padding(.horizontal)
                    }
                    
                    VStack(alignment: .leading) {
                        Text("Regional Context").font(.headline).padding(.horizontal)
                        
                        Map(initialPosition: .region(MKCoordinateRegion(
                            center: CLLocationCoordinate2D(latitude: location.lat, longitude: location.lng),
                            span: MKCoordinateSpan(latitudeDelta: 30.0, longitudeDelta: 30.0)
                        )))
                        .disabled(true)
                        .frame(height: 250)
                        .cornerRadius(10)
                        .padding(.horizontal)
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle(location.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

