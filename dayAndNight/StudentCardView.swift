//
//  StudentCardView.swift
//  dayAndNight
//
//  Created by Tyler Stier on 12/9/25.
//

import SwiftUI

struct StudentCardView: View {
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Profile Header
                    VStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(
                                    .linearGradient(
                                        colors: [.blue.opacity(0.6), .purple.opacity(0.6)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 140, height: 140)
                            
                            Image(systemName: "person.2.fill")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 70, height: 70)
                                .foregroundColor(.white)
                        }
                        .shadow(color: Color.blue.opacity(0.3), radius: 10, x: 0, y: 5)
                        .padding(.top, 20)
                        
                        VStack(spacing: 8) {
                            Text("JB and Tyler")
                                .font(.title)
                                .fontWeight(.bold)
                            
                            Text("CPSC-357: iOS App Development")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.bottom, 8)
                    
                    // Course Info Card
                    VStack(alignment: .leading, spacing: 16) {
                        Label("Course Information", systemImage: "book.fill")
                            .font(.headline)
                            .foregroundColor(.blue)
                        
                        Divider()
                        
                        InfoRow(icon: "doc.text.fill", iconColor: .orange, label: "Assignment", value: "Final Project")
                        InfoRow(icon: "calendar", iconColor: .red, label: "Date", value: "December 2025")
                        InfoRow(icon: "graduationcap.fill", iconColor: .green, label: "Course", value: "CPSC-357")
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(16)
                    .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
                    
                    // Project Card
                    VStack(alignment: .leading, spacing: 12) {
                        Label("Project Details", systemImage: "lightbulb.fill")
                            .font(.headline)
                            .foregroundColor(.orange)
                        
                        Divider()
                        
                        Text("Daylight Visualizer")
                            .font(.title3)
                            .fontWeight(.semibold)
                        
                        Text("An interactive iOS application for exploring and comparing sunlight patterns across different global locations throughout the year.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(16)
                    .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Student Profile")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct InfoRow: View {
    let icon: String
    let iconColor: Color
    let label: String
    let value: String
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(iconColor)
                .frame(width: 28, height: 28)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text(value)
                    .font(.body)
                    .foregroundColor(.primary)
            }
            
            Spacer()
        }
    }
}

#Preview {
    StudentCardView()
}
