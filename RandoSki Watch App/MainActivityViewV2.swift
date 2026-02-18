//
//  MainActivityViewV2.swift
//  RandoSki Watch App
//
//  Version 2 avec WorkoutManager intégré
//  Created by Romain DEMOUSTIER on 15/02/2026.
//

import SwiftUI
import Combine

/// Version améliorée de MainActivityView avec WorkoutManager
/// Pour utiliser cette version :
/// 1. Renommer MainActivityView.swift en MainActivityViewV1.swift
/// 2. Renommer ce fichier en MainActivityView.swift
/// 3. Mettre à jour ContentView pour passer workoutManager

struct MainActivityViewV2: View {
    @State private var currentTime = Date.now
    @State private var currentPage = 0
    let workoutManager: WorkoutManager
    
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var heartRate: Int {
        Int(workoutManager.healthKitManager.heartRate.rounded())
    }
    
    var body: some View {
        ZStack(alignment: .top) {
            TabView(selection: $currentPage) {
                // Page principale
                mainStatsView
                    .tag(0)
                
                // Page 2 - Zones FC
                HeartRateZoneView(heartRate: heartRate)
                    .tag(1)
                
                // Page 3 - Stats détaillées
                secondaryStatsView
                    .tag(2)
                
                // Page 4 - Carte (placeholder)
                mapPlaceholderView
                    .tag(3)
            }
            .tabViewStyle(.page)
            .onReceive(timer) { _ in
                currentTime = Date.now
                
                // Mettre à jour les stats
                let hr = Int(workoutManager.healthKitManager.heartRate.rounded())
                if hr > 0 {
                    workoutManager.updateHeartRate(hr)
                }
                
                // Calculer les calories
                workoutManager.estimateCalories()
            }
            .onAppear {
                workoutManager.healthKitManager.startHeartRateMonitoring()
            }
            .onDisappear {
                workoutManager.healthKitManager.stopHeartRateMonitoring()
            }
            
            // Indicateur de page - discret en haut
            pageIndicator
                .padding(.top, 4)
        }
    }
    
    // MARK: - Indicateur de page
    private var pageIndicator: some View {
        HStack(spacing: 4) {
            ForEach(0..<4) { index in
                Circle()
                    .fill(currentPage == index ? Color.white : Color.white.opacity(0.3))
                    .frame(width: 4, height: 4)
                    .animation(.easeInOut(duration: 0.2), value: currentPage)
            }
        }
    }
    
    // MARK: - Page principale
    private var mainStatsView: some View {
        VStack(spacing: 0) {
            // Heure
            Text(currentTime, style: .time)
                .font(.system(size: 48, weight: .heavy))
                .foregroundStyle(.white)
                .padding(.top, 2)
            
            Spacer()
            
            // Fréquence cardiaque
            VStack(spacing: 2) {
                Text("\(heartRate)")
                    .font(.system(size: 48, weight: .heavy))
                    .foregroundStyle(.red)
                    .contentTransition(.numericText())
                
                // Indicateur de zone
                if heartRate > 0 {
                    let zone = HeartRateZone.zone(for: heartRate)
                    HStack(spacing: 4) {
                        Circle()
                            .fill(zone.color)
                            .frame(width: 6, height: 6)
                        Text(zone.name)
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(zone.color)
                            .textCase(.uppercase)
                    }
                }
            }
            
            Spacer()
            
            // Altitude (placeholder - à remplacer par CoreLocation)
            HStack(alignment: .lastTextBaseline, spacing: 8) {
                Text(String(format: "%.0f", workoutManager.maxAltitude))
                    .font(.system(size: 48, weight: .heavy))
                    .foregroundStyle(Color(red: 1.0, green: 0.42, blue: 0))
                    .contentTransition(.numericText())
                
                Text("m")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.secondary)
            }
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity)
            .overlay(alignment: .top) {
                Divider()
            }
            .overlay(alignment: .bottom) {
                Divider()
            }
            
            // Stats du bas
            HStack {
                VStack(spacing: 1) {
                    Text("DURÉE")
                        .font(.system(size: 9, weight: .regular))
                        .foregroundStyle(.secondary)
                        .textCase(.uppercase)
                        .kerning(1)
                    
                    Text(formatDuration(workoutManager.totalDuration))
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(.green)
                        .monospacedDigit()
                }
                .frame(maxWidth: .infinity)
                
                VStack(spacing: 1) {
                    Text("D+")
                        .font(.system(size: 9, weight: .regular))
                        .foregroundStyle(.secondary)
                        .textCase(.uppercase)
                        .kerning(1)
                    
                    Text("+\(Int(workoutManager.totalElevationGain))m")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(.blue)
                        .monospacedDigit()
                        .contentTransition(.numericText())
                }
                .frame(maxWidth: .infinity)
            }
            .padding(.top, 4)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
    }
    
    // MARK: - Page stats détaillées
    private var secondaryStatsView: some View {
        ScrollView {
            VStack(spacing: 12) {
                Text("Statistiques")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.orange)
                    .textCase(.uppercase)
                
                VStack(spacing: 8) {
                    statRow(
                        label: "Distance",
                        value: String(format: "%.1f km", workoutManager.totalDistance)
                    )
                    
                    statRow(
                        label: "FC moyenne",
                        value: "\(workoutManager.averageHeartRate) bpm",
                        valueColor: .red
                    )
                    
                    statRow(
                        label: "FC max",
                        value: "\(workoutManager.maxHeartRate) bpm",
                        valueColor: .red
                    )
                    
                    statRow(
                        label: "FC min",
                        value: workoutManager.minHeartRate < 999 ? "\(workoutManager.minHeartRate) bpm" : "-- bpm",
                        valueColor: .red
                    )
                    
                    statRow(
                        label: "Alt. max",
                        value: String(format: "%.0f m", workoutManager.maxAltitude)
                    )
                    
                    statRow(
                        label: "Alt. min",
                        value: workoutManager.minAltitude < 9999 ? String(format: "%.0f m", workoutManager.minAltitude) : "-- m"
                    )
                    
                    statRow(
                        label: "Calories",
                        value: String(format: "%.0f kcal", workoutManager.estimatedCalories),
                        valueColor: .orange
                    )
                }
            }
            .padding()
        }
    }
    
    private func statRow(label: String, value: String, valueColor: Color = .white) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(valueColor)
                .monospacedDigit()
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(Color(white: 0.11))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
    
    // MARK: - Page carte
    private var mapPlaceholderView: some View {
        VStack {
            Image(systemName: "map.fill")
                .font(.system(size: 40))
                .foregroundStyle(.orange)
                .padding(.bottom, 8)
            
            Text("Carte")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.secondary)
            
            Text("À venir avec CoreLocation")
                .font(.system(size: 10))
                .foregroundStyle(.secondary)
        }
    }
    
    // MARK: - Helper
    private func formatDuration(_ seconds: TimeInterval) -> String {
        let hours = Int(seconds) / 3600
        let minutes = (Int(seconds) % 3600) / 60
        let secs = Int(seconds) % 60
        return String(format: "%d:%02d:%02d", hours, minutes, secs)
    }
}

#Preview {
    let manager = WorkoutManager(healthKitManager: HealthKitManager())
    manager.startWorkout()
    return MainActivityViewV2(workoutManager: manager)
}
