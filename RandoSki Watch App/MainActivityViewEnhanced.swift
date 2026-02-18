//
//  MainActivityViewEnhanced.swift
//  RandoSki Watch App
//
//  Version améliorée avec navigation Digital Crown optimisée
//  Created by Romain DEMOUSTIER on 18/02/2026.
//

import SwiftUI
import Combine
import WatchKit

/// Version améliorée avec :
/// - Indicateur de page avec icônes
/// - Feedback haptique lors du changement de page
/// - Transitions animées
/// - Navigation fluide optimisée

struct MainActivityViewEnhanced: View {
    @State private var duration: TimeInterval = 0
    @State private var currentPage = 0
    @State private var maxHeartRate: Int = 0
    @State private var heartRateSum: Double = 0
    @State private var heartRateSamples: Int = 0
    @State private var isPaused = false
    @State private var showingEndConfirmation = false
    
    let locationManager: LocationManager
    let healthKitManager: HealthKitManager
    let startDate: Date
    let onPause: () -> Void
    let onEnd: (WorkoutData) -> Void
    
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var heartRate: Int {
        Int(healthKitManager.heartRate.rounded())
    }
    
    var altitude: Int {
        Int(locationManager.altitude.rounded())
    }
    
    var elevationGain: Int {
        Int(locationManager.totalElevationGain.rounded())
    }
    
    var distance: Double {
        locationManager.distanceKm
    }
    
    var body: some View {
        ZStack(alignment: .top) {
            TabView(selection: $currentPage) {
                // Page 1 - Stats principales
                mainStatsView
                    .tag(0)
                    .containerBackground(Color.black.gradient, for: .tabView)
                
                // Page 2 - Statistiques détaillées
                secondaryStatsView
                    .tag(1)
                    .containerBackground(Color.black.gradient, for: .tabView)
                
                // Page 3 - Contrôles
                controlsView
                    .tag(2)
                    .containerBackground(Color.black.gradient, for: .tabView)
            }
            .tabViewStyle(.page)
            .animation(.smooth(duration: 0.3), value: currentPage)
            .onChange(of: currentPage) { oldValue, newValue in
                // Feedback haptique léger
                WKInterfaceDevice.current().play(.click)
            }
            .onReceive(timer) { _ in
                if !isPaused {
                    duration = Date.now.timeIntervalSince(startDate)
                    
                    let currentHR = heartRate
                    if currentHR > maxHeartRate {
                        maxHeartRate = currentHR
                    }
                    if currentHR > 0 {
                        heartRateSum += Double(currentHR)
                        heartRateSamples += 1
                    }
                }
            }
            .onAppear {
                healthKitManager.startHeartRateMonitoring()
            }
            .onDisappear {
                healthKitManager.stopHeartRateMonitoring()
            }
            
            // Indicateur de page amélioré
            enhancedPageIndicator
                .padding(.top, 6)
        }
    }
    
    // MARK: - Indicateur de page amélioré
    private var enhancedPageIndicator: some View {
        HStack(spacing: 6) {
            pageIcon("heart.fill", isActive: currentPage == 0, color: .red)
            pageIcon("chart.line.uptrend.xyaxis", isActive: currentPage == 1, color: .blue)
            pageIcon("gearshape.fill", isActive: currentPage == 2, color: .orange)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(
            Capsule()
                .fill(.ultraThinMaterial)
                .opacity(0.6)
        )
    }
    
    private func pageIcon(_ systemName: String, isActive: Bool, color: Color) -> some View {
        Image(systemName: systemName)
            .font(.system(size: isActive ? 10 : 8))
            .foregroundStyle(isActive ? color : Color.white.opacity(0.3))
            .scaleEffect(isActive ? 1.2 : 1.0)
            .animation(.spring(duration: 0.3), value: isActive)
    }
    
    // MARK: - Page principale
    private var mainStatsView: some View {
        VStack(spacing: 0) {
            // Espaceur pour l'indicateur
            Spacer().frame(height: 20)
            
            // Indicateur GPS compact
            if locationManager.isSearchingForSignal {
                HStack(spacing: 4) {
                    Image(systemName: "location.fill")
                        .font(.system(size: 10))
                    Text("GPS...")
                        .font(.system(size: 10, weight: .medium))
                }
                .foregroundStyle(.orange)
                .frame(height: 14)
            } else if !locationManager.isGPSReady {
                HStack(spacing: 4) {
                    Image(systemName: "location.slash")
                        .font(.system(size: 10))
                    Text("Pas de GPS")
                        .font(.system(size: 10, weight: .medium))
                }
                .foregroundStyle(.red)
                .frame(height: 14)
            } else {
                Spacer().frame(height: 2)
            }
            
            Spacer(minLength: 0)
            
            // Fréquence cardiaque
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text("\(heartRate)")
                    .font(.system(size: 70, weight: .light, design: .rounded))
                    .foregroundStyle(.white)
                    .contentTransition(.numericText())
                
                Text("bpm")
                    .font(.system(size: 13, weight: .regular))
                    .foregroundStyle(.secondary)
            }
            
            Spacer(minLength: 0)
            
            Divider()
            
            Spacer(minLength: 0)
            
            // Altitude
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text("\(altitude)")
                    .font(.system(size: 70, weight: .light, design: .rounded))
                    .foregroundStyle(.white)
                    .contentTransition(.numericText())
                
                Text("m")
                    .font(.system(size: 13, weight: .regular))
                    .foregroundStyle(.secondary)
            }
            
            Spacer(minLength: 0)
            
            Divider()
            
            // Stats du bas
            HStack(spacing: 8) {
                VStack(spacing: 1) {
                    Text("DURÉE")
                        .font(.system(size: 8, weight: .regular))
                        .foregroundStyle(.secondary)
                        .textCase(.uppercase)
                        .kerning(0.5)
                    
                    Text(formatDuration(duration))
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                        .foregroundStyle(.green)
                        .monospacedDigit()
                }
                .frame(maxWidth: .infinity)
                
                VStack(spacing: 1) {
                    Text("D+")
                        .font(.system(size: 8, weight: .regular))
                        .foregroundStyle(.secondary)
                        .textCase(.uppercase)
                        .kerning(0.5)
                    
                    HStack(alignment: .lastTextBaseline, spacing: 2) {
                        Text("+\(elevationGain)")
                            .font(.system(size: 16, weight: .medium, design: .rounded))
                            .foregroundStyle(.blue)
                            .monospacedDigit()
                            .contentTransition(.numericText())
                        
                        Text("m")
                            .font(.system(size: 8, weight: .regular))
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(maxWidth: .infinity)
            }
            .padding(.vertical, 4)
        }
        .padding(.horizontal, 4)
    }
    
    // MARK: - Page secondaire
    private var secondaryStatsView: some View {
        VStack(spacing: 0) {
            // Espaceur pour l'indicateur
            Spacer().frame(height: 20)
            
            Spacer(minLength: 0)
            
            // Vitesse de montée 5 min
            VStack(spacing: 4) {
                Text("5 MIN")
                    .font(.system(size: 10, weight: .regular))
                    .foregroundStyle(.secondary)
                    .textCase(.uppercase)
                
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    if let rate5 = locationManager.climbingRate(overLastMinutes: 5) {
                        Text(String(format: "%.0f", rate5))
                            .font(.system(size: 70, weight: .light, design: .rounded))
                            .foregroundStyle(.white)
                            .contentTransition(.numericText())
                    } else {
                        Text("--")
                            .font(.system(size: 70, weight: .light, design: .rounded))
                            .foregroundStyle(.secondary)
                    }
                    
                    Text("m/h")
                        .font(.system(size: 13, weight: .regular))
                        .foregroundStyle(.secondary)
                }
            }
            
            Spacer(minLength: 0)
            
            Divider()
            
            Spacer(minLength: 0)
            
            // Vitesse de montée 15 min
            VStack(spacing: 4) {
                Text("15 MIN")
                    .font(.system(size: 10, weight: .regular))
                    .foregroundStyle(.secondary)
                    .textCase(.uppercase)
                
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    if let rate15 = locationManager.climbingRate(overLastMinutes: 15) {
                        Text(String(format: "%.0f", rate15))
                            .font(.system(size: 70, weight: .light, design: .rounded))
                            .foregroundStyle(.white)
                            .contentTransition(.numericText())
                    } else {
                        Text("--")
                            .font(.system(size: 70, weight: .light, design: .rounded))
                            .foregroundStyle(.secondary)
                    }
                    
                    Text("m/h")
                        .font(.system(size: 13, weight: .regular))
                        .foregroundStyle(.secondary)
                }
            }
            
            Spacer(minLength: 0)
            
            Divider()
            
            // Stats du bas
            HStack(spacing: 8) {
                VStack(spacing: 1) {
                    Text("DURÉE")
                        .font(.system(size: 8, weight: .regular))
                        .foregroundStyle(.secondary)
                        .textCase(.uppercase)
                        .kerning(0.5)
                    
                    Text(formatDuration(duration))
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                        .foregroundStyle(.green)
                        .monospacedDigit()
                }
                .frame(maxWidth: .infinity)
                
                VStack(spacing: 1) {
                    Text("D+")
                        .font(.system(size: 8, weight: .regular))
                        .foregroundStyle(.secondary)
                        .textCase(.uppercase)
                        .kerning(0.5)
                    
                    HStack(alignment: .lastTextBaseline, spacing: 2) {
                        Text("+\(elevationGain)")
                            .font(.system(size: 16, weight: .medium, design: .rounded))
                            .foregroundStyle(.blue)
                            .monospacedDigit()
                            .contentTransition(.numericText())
                        
                        Text("m")
                            .font(.system(size: 8, weight: .regular))
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(maxWidth: .infinity)
            }
            .padding(.vertical, 4)
        }
        .padding(.horizontal, 4)
    }
    
    // MARK: - Page contrôles
    private var controlsView: some View {
        VStack(spacing: 0) {
            // Espaceur pour l'indicateur
            Spacer().frame(height: 20)
            
            // Statut
            Text(isPaused ? "⏸ PAUSE" : "▶️ ACTIF")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(isPaused ? .orange : .green)
                .textCase(.uppercase)
                .padding(.top, 4)
            
            Spacer(minLength: 0)
            
            // Durée
            Text(formatDuration(duration))
                .font(.system(size: 52, weight: .light, design: .rounded))
                .foregroundStyle(.white)
                .monospacedDigit()
            
            Spacer(minLength: 0)
            
            // Boutons
            VStack(spacing: 8) {
                Button {
                    togglePause()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: isPaused ? "play.fill" : "pause.fill")
                            .font(.system(size: 16))
                        Text(isPaused ? "Reprendre" : "Pause")
                            .font(.system(size: 15, weight: .semibold))
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(isPaused ? Color.green : Color.orange)
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                }
                .buttonStyle(.plain)
                
                Button {
                    showingEndConfirmation = true
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "stop.fill")
                            .font(.system(size: 16))
                        Text("Terminer")
                            .font(.system(size: 15, weight: .semibold))
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color.red)
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 8)
            .padding(.bottom, 6)
        }
        .alert("Terminer ?", isPresented: $showingEndConfirmation) {
            Button("Annuler", role: .cancel) { }
            Button("Terminer", role: .destructive) {
                endActivity()
            }
        } message: {
            Text("La session sera sauvegardée.")
        }
    }
    
    // MARK: - Helper
    private func formatDuration(_ seconds: TimeInterval) -> String {
        let hours = Int(seconds) / 3600
        let minutes = (Int(seconds) % 3600) / 60
        let secs = Int(seconds) % 60
        return String(format: "%d:%02d:%02d", hours, minutes, secs)
    }
    
    // MARK: - Actions
    private func togglePause() {
        isPaused.toggle()
        
        // Feedback haptique fort
        WKInterfaceDevice.current().play(.start)
        
        if isPaused {
            locationManager.pauseTracking()
            print("⏸️ Activité en pause")
        } else {
            locationManager.resumeTracking()
            print("▶️ Activité reprise")
        }
    }
    
    private func endActivity() {
        // Feedback haptique de fin
        WKInterfaceDevice.current().play(.stop)
        
        locationManager.stopTracking()
        healthKitManager.stopHeartRateMonitoring()
        
        let averageHR = heartRateSamples > 0 ? Int(heartRateSum / Double(heartRateSamples)) : 0
        
        let workoutData = WorkoutData(
            duration: duration,
            distance: distance,
            maxAltitude: locationManager.maxAltitude,
            minAltitude: locationManager.minAltitude < 9999 ? locationManager.minAltitude : 0,
            maxHeartRate: maxHeartRate,
            averageHeartRate: averageHR,
            elevationGain: locationManager.totalElevationGain,
            elevationLoss: locationManager.totalElevationLoss,
            calories: healthKitManager.activeEnergyBurned,
            maxSpeed: locationManager.maxSpeed * 3.6,
            startDate: startDate,
            endDate: Date.now
        )
        
        Task {
            do {
                try await healthKitManager.saveWorkout(
                    start: startDate,
                    end: Date.now,
                    duration: duration,
                    distance: distance,
                    elevationGain: locationManager.totalElevationGain,
                    calories: healthKitManager.activeEnergyBurned,
                    locations: locationManager.locationPoints
                )
                print("✅ Workout sauvegardé avec \(locationManager.locationPoints.count) points GPS")
            } catch {
                print("❌ Erreur lors de la sauvegarde: \(error)")
            }
        }
        
        onEnd(workoutData)
    }
}

#Preview {
    MainActivityViewEnhanced(
        locationManager: LocationManager(),
        healthKitManager: HealthKitManager(),
        startDate: Date.now,
        onPause: {
            print("Pause demandée")
        },
        onEnd: { data in
            print("Activité terminée: \(data)")
        }
    )
}
