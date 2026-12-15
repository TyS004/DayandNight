//
//  ContentView.swift
//  dayAndNight
//
//  Created by JB on 12/3/25.
//

import SwiftUI

struct ContentView: View {
    // state object for DaylightViewModel
    @StateObject private var viewModel = DaylightViewModel()

    var body: some View {
        TabView {
            HomeView(locations: $viewModel.locations)
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
            
            VisualizerView(viewModel: viewModel)
                .tabItem {
                    Label("Graph", systemImage: "chart.xyaxis.line")
                }
            
            AnalyzeView(viewModel: viewModel)
                .tabItem {
                    Label("Analyze", systemImage: "list.number")
                }
            
            StudentCardView()
                .tabItem {
                    Label("Student", systemImage: "person.text.rectangle")
                }
            
            AboutView()
                .tabItem {
                    Label("About", systemImage: "info.circle")
                }
        }
        .preferredColorScheme(.dark)
    }
}

