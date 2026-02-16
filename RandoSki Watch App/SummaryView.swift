//
//  SummaryView.swift
//  RandoSki Watch App
//
//  Created by Romain DEMOUSTIER on 15/02/2026.
//

import SwiftUI

struct SummaryView: View {
    let workoutData: WorkoutData
    var onDone: () -> Void
    
    var body: some View {
        ScrollView {
            VStack(spacing: 10) {
                // Titre
                Text("Résumé")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.orange)
                    .textCase(.uppercase)
                    .padding(.top, 4)
                
                // Grid de stats
                LazyVGrid(columns: [
                    GridItem(.flexible(), spacing: 6),
                    GridItem(.flexible(), spacing: 6)
                ], spacing: 6) {
                    // Durée
                    summaryCard(
                        label: "Durée",
                        value: formatDuration(workoutData.duration),
                        color: .green,
                        unit: nil
                    )
                    
                    // Distance
                    summaryCard(
                        label: "Distance",
                        value: String(format: "%.1f", workoutData.distance),
                        color: .white,
                        unit: "km"
                    )
                    
                    // Altitude max
                    summaryCard(
                        label: "Altitude max",
                        value: "\(Int(workoutData.maxAltitude))",
                        color: Color(red: 1.0, green: 0.42, blue: 0),
                        unit: "m"
                    )
                    
                    // FC moyenne
                    summaryCard(
                        label: "FC moy",
                        value: "\(workoutData.averageHeartRate)",
                        color: .red,
                        unit: "bpm"
                    )
                    
                    // Dénivelé +
                    summaryCard(
                        label: "Dénivelé +",
                        value: "\(Int(workoutData.elevationGain))",
                        color: .blue,
                        unit: "m"
                    )
                    
                    // Calories
                    summaryCard(
                        label: "Calories",
                        value: "\(Int(workoutData.calories))",
                        color: .white,
                        unit: "kcal"
                    )
                }
                .padding(.horizontal, 14)
                
                // Bouton OK
                Button(action: onDone) {
                    Text("OK")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(.blue)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 14)
                .padding(.top, 8)
                .padding(.bottom, 20)
            }
            .padding(.vertical, 10)
        }
        .navigationTitle("Résumé")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private func summaryCard(label: String, value: String, color: Color, unit: String?) -> some View {
        VStack(spacing: 2) {
            Text(label)
                .font(.system(size: 9, weight: .regular))
                .foregroundStyle(.secondary)
                .textCase(.uppercase)
                .kerning(0.5)
            
            HStack(alignment: .firstTextBaseline, spacing: 0) {
                Text(value)
                    .font(.system(size: 17, weight: .heavy))
                    .foregroundStyle(color)
                
                if let unit = unit {
                    Text(" \(unit)")
                        .font(.system(size: 9))
                        .foregroundStyle(.secondary)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .padding(.horizontal, 8)
        .background(Color(white: 0.11))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
    
    private func formatDuration(_ seconds: TimeInterval) -> String {
        let hours = Int(seconds) / 3600
        let minutes = (Int(seconds) % 3600) / 60
        let secs = Int(seconds) % 60
        return String(format: "%d:%02d:%02d", hours, minutes, secs)
    }
}

#Preview {
    SummaryView(
        workoutData: WorkoutData(
            duration: 5025,
            distance: 8.7,
            maxAltitude: 2847,
            minAltitude: 1600,
            maxHeartRate: 175,
            averageHeartRate: 145,
            elevationGain: 1247,
            elevationLoss: 1247,
            calories: 892,
            maxSpeed: 45.2,
            startDate: Date.now.addingTimeInterval(-5025),
            endDate: Date.now
        ),
        onDone: {}
    )
}
