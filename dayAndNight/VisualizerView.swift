//
//  VisualizerView.swift
//  dayAndNight
//
//  Created by JB on 12/3/25.
//

import SwiftUI
import Charts

struct VisualizerView: View {
    @ObservedObject var viewModel: DaylightViewModel
    private let feedback = UIImpactFeedbackGenerator(style: .light)
    
    var body: some View {
        ZStack {
            // Main Background
            Color(hex: "0a0a0f").edgesIgnoringSafeArea(.all)
            
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 25) {
                    headerSection
                    
                    // Main Content Card
                    VStack(spacing: 20) {
                        searchSection
                        locationsChips
                        chartSection
                        
                        // Dynamic Info Panel
                        if let selectedIndex = viewModel.selectedDayIndex {
                            infoPanel(dayIndex: selectedIndex)
                                .transition(.opacity.combined(with: .move(edge: .bottom)))
                        }
                    }
                    .padding(20)
                    .background(
                        RoundedRectangle(cornerRadius: 24)
                            .fill(LinearGradient(colors: [Color(hex: "16161f"), Color(hex: "0f0f14")], startPoint: .top, endPoint: .bottom))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .strokeBorder(LinearGradient(colors: [Color(hex: "2a2a3e"), Color.clear], startPoint: .top, endPoint: .bottom), lineWidth: 1)
                    )
                    .shadow(color: Color.black.opacity(0.3), radius: 20, x: 0, y: 10)
                    
                    legendSection
                    
                    // Spacer for bottom tab bar
                    Spacer().frame(height: 50)
                }
                .padding(.horizontal)
                .padding(.top, 10)
            }
        }
    }
    
    
    var headerSection: some View {
        VStack(spacing: 8) {
            Text("Annual Daylight")
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .minimumScaleFactor(0.5)
                .lineLimit(1)
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color(hex: "FFD700"), Color(hex: "FF8C00")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            Text("Compare solar patterns worldwide")
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(Color(hex: "8a8a9e"))
                .minimumScaleFactor(0.8)
                .lineLimit(1)
        }
    }
    
    var searchSection: some View {
        VStack(spacing: 10) {
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.gray)
                
                TextField("Search city or location...", text: $viewModel.searchQuery)
                    .foregroundColor(.white)
                    .accentColor(.orange)
                
                if viewModel.isSearching {
                    ProgressView()
                        .tint(.orange)
                        .scaleEffect(0.8)
                }
            }
            .padding(14)
            .background(Color(hex: "0a0a0f"))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color(hex: "2a2a3e"), lineWidth: 1)
            )
            
            // Search Suggestions Dropdown
            if !viewModel.searchSuggestions.isEmpty {
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        ForEach(viewModel.searchSuggestions) { suggestion in
                            Button(action: {
                                withAnimation {
                                    viewModel.addLocation(from: suggestion)
                                }
                            }) {
                                HStack {
                                    Image(systemName: "mappin.and.ellipse")
                                        .foregroundColor(Color(hex: "FF8C00"))
                                    Text(suggestion.display_name)
                                        .foregroundColor(.white)
                                        .font(.system(size: 14))
                                    Spacer()
                                }
                                .padding()
                                .background(Color(hex: "12121a"))
                            }
                            if suggestion.id != viewModel.searchSuggestions.last?.id {
                                Divider().background(Color(hex: "2a2a3e"))
                            }
                        }
                    }
                }
                .frame(maxHeight: 200)
                .cornerRadius(12)
                .shadow(color: .black.opacity(0.5), radius: 10)
            }
        }
        .zIndex(100)
    }
    
    var locationsChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(viewModel.locations) { location in
                    HStack(spacing: 10) {
                        Circle()
                            .fill(location.color)
                            .frame(width: 8, height: 8)
                            .shadow(color: location.color.opacity(0.5), radius: 4)
                        
                        Text(location.name)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white)
                        
                        if viewModel.locations.count > 1 {
                            Button(action: {
                                withAnimation {
                                    viewModel.removeLocation(id: location.id)
                                }
                            }) {
                                Image(systemName: "xmark.circle.fill")
                                    .symbolRenderingMode(.hierarchical)
                                    .foregroundColor(Color(hex: "8a8a9e"))
                            }
                        }
                    }
                    .padding(.vertical, 10)
                    .padding(.horizontal, 14)
                    .background(
                        Capsule()
                            .fill(Color(hex: "0a0a0f"))
                    )
                    .overlay(
                        Capsule()
                            .strokeBorder(location.color.opacity(0.3), lineWidth: 1)
                    )
                }
            }
            .padding(.vertical, 5)
        }
    }
    
    var chartSection: some View {
        Chart {
            ForEach(viewModel.locations) { location in
                if let data = viewModel.solarData[location.id] {
                    ForEach(data) { day in
                        LineMark(
                            x: .value("Day", day.dayOfYear),
                            y: .value("Hours", day.daylightHours),
                            series: .value("Location", location.name)
                        )
                        .foregroundStyle(location.color)
                        .interpolationMethod(.catmullRom)
                        .lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round))
                    }
                }
            }
            
            // Enhanced Selection Indicator
            if let selectedIndex = viewModel.selectedDayIndex {
                RuleMark(x: .value("Selected Day", selectedIndex))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.clear, .white.opacity(0.6), .clear],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .lineStyle(StrokeStyle(lineWidth: 2, dash: [6, 4]))
                    .annotation(position: .top, alignment: .center) {
                        Text("Day \(selectedIndex)")
                            .font(.caption2)
                            .bold()
                            .foregroundColor(.white)
                            .padding(4)
                            .background(Color(hex: "0a0a0f").opacity(0.8))
                            .cornerRadius(4)
                            .offset(y: -10)
                    }
            }
        }
        .chartYScale(domain: 0...24)
        .chartXScale(domain: 0...366)
        .chartYAxis {
            AxisMarks(position: .leading, values: [0, 6, 12, 18, 24]) { value in
                AxisGridLine(stroke: StrokeStyle(lineWidth: 1, dash: [4, 4])).foregroundStyle(Color(hex: "2a2a3e"))
                AxisTick().foregroundStyle(Color(hex: "2a2a3e"))
                AxisValueLabel {
                    if let intValue = value.as(Int.self) {
                        Text("\(intValue)h")
                            .font(.caption)
                            .fontWeight(.medium)
                            .foregroundColor(Color(hex: "8a8a9e"))
                    }
                }
            }
        }
        .chartXAxis {
            AxisMarks(values: [0, 91, 182, 273, 365]) { value in
                AxisGridLine(stroke: StrokeStyle(lineWidth: 1, dash: [4, 4])).foregroundStyle(Color(hex: "2a2a3e"))
                AxisTick().foregroundStyle(Color(hex: "2a2a3e"))
                AxisValueLabel {
                    if let intValue = value.as(Int.self) {
                        let label = switch intValue {
                            case 0: "Jan"
                            case 91: "Apr"
                            case 182: "Jul"
                            case 273: "Oct"
                            case 365: "Dec"
                            default: ""
                        }
                        Text(label)
                            .font(.caption)
                            .fontWeight(.medium)
                            .foregroundColor(Color(hex: "8a8a9e"))
                    }
                }
            }
        }
        .frame(height: 320)
        .chartOverlay { proxy in
            GeometryReader { geometry in
                Rectangle().fill(.clear).contentShape(Rectangle())
                    .highPriorityGesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { value in
                                guard let plotFrame = proxy.plotFrame else { return }
                                let originX = geometry[plotFrame].origin.x
                                let x = value.location.x - originX
                                
                                if let day: Int = proxy.value(atX: x) {
                                    let clampedDay = min(max(day, 1), 365)
                                    if viewModel.selectedDayIndex != clampedDay {
                                        viewModel.selectedDayIndex = clampedDay
                                        feedback.impactOccurred(intensity: 0.4)
                                    }
                                }
                            }
                    )
            }
        }
    }
    
    func infoPanel(dayIndex: Int) -> some View {
        VStack(alignment: .leading, spacing: 15) {
            // Date Header
            if let firstLoc = viewModel.locations.first,
               let data = viewModel.solarData[firstLoc.id],
               dayIndex - 1 < data.count, dayIndex > 0 {
                HStack {
                    Image(systemName: "calendar")
                        .foregroundColor(Color(hex: "FFD700"))
                    Text(data[dayIndex - 1].date.formatted(date: .long, time: .omitted))
                        .font(.headline)
                        .foregroundStyle(.white)
                }
                .padding(.bottom, 5)
            }
            
            VStack(spacing: 15) {
                ForEach(viewModel.locations) { location in
                    if let data = viewModel.solarData[location.id], dayIndex - 1 < data.count, dayIndex > 0 {
                        let dayData = data[dayIndex - 1]
                        
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Circle().fill(location.color).frame(width: 6, height: 6)
                                Text(location.name)
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(.white)
                                Spacer()
                                Text(String(format: "%.1fh", dayData.daylightHours))
                                    .font(.system(size: 18, weight: .black, design: .rounded))
                                    .foregroundColor(location.color)
                            }
                            
                            Divider().background(Color(hex: "2a2a3e"))
                            
                            HStack {
                                DetailColumn(title: "Sunrise", value: dayData.sunrise.formatted(date: .omitted, time: .shortened), icon: "sunrise.fill")
                                Spacer()
                                DetailColumn(title: "Sunset", value: dayData.sunset.formatted(date: .omitted, time: .shortened), icon: "sunset.fill", alignment: .trailing)
                            }
                        }
                        .padding(16)
                        .background(Color(hex: "0a0a0f").opacity(0.6))
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(location.color.opacity(0.3), lineWidth: 1)
                        )
                    }
                }
            }
        }
        .padding(15)
        .background(Color(hex: "12121a"))
        .cornerRadius(16)
    }
    
    var legendSection: some View {
        HStack(spacing: 15) {
            LegendItem(color: Color(hex: "7FFF00"), text: "Spring")
            LegendItem(color: Color(hex: "FFD700"), text: "Summer")
            LegendItem(color: Color(hex: "FFA500"), text: "Fall")
            LegendItem(color: Color(hex: "4169E1"), text: "Winter")
        }
        .padding(.bottom, 10)
    }
}


struct DetailColumn: View {
    let title: String
    let value: String
    let icon: String
    var alignment: HorizontalAlignment = .leading
    
    var body: some View {
        VStack(alignment: alignment, spacing: 2) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.caption2)
                Text(title.uppercased())
                    .font(.system(size: 10, weight: .bold))
            }
            .foregroundColor(Color(hex: "8a8a9e"))
            
            Text(value)
                .font(.system(size: 13, weight: .medium, design: .monospaced))
                .foregroundColor(.white.opacity(0.9))
        }
    }
}

struct LegendItem: View {
    let color: Color
    let text: String
    
    var body: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(color)
                .frame(width: 6, height: 6)
                .shadow(color: color.opacity(0.6), radius: 2)
            Text(text)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(Color(hex: "8a8a9e"))
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 10)
        .background(Capsule().fill(Color(hex: "0a0a0f")))
        .overlay(Capsule().stroke(Color(hex: "2a2a3e"), lineWidth: 1))
    }
}
