//
//  MainActivityView.swift
//  RandoSki Watch App
//
//  Created by Romain DEMOUSTIER on 15/02/2026.
//

import SwiftUI
import Combine

struct MainActivityView: View {
    @State private var duration: TimeInterval = 0
    @State private var currentPage = 0
    @State private var maxHeartRate: Int = 0
    @State private var heartRateSum: Double = 0
    @State private var heartRateSamples: Int = 0
    @State private var showingEndConfirmation = false
    @State private var totalPausedTime: TimeInterval = 0
    @State private var pauseStartTime: Date?
    
    let locationManager: LocationManager
    let healthKitManager: HealthKitManager
    let startDate: Date
    let onPause: () -> Void  // Callback pour mettre en pause
    let onEnd: (WorkoutData) -> Void  // Callback avec les données
    
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    /// Source de vérité unique : l'état de la session HKWorkoutSession
    /// (mis à jour par le delegate, que la pause vienne de l'UI ou du bouton Action)
    var isPaused: Bool {
        healthKitManager.isPaused
    }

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
        healthKitManager.totalDistance / 1000.0 // mètres → km
    }
    
    var body: some View {
        TabView(selection: $currentPage) {
            // Page 1 — FC + Altitude
            page1_mainStats.tag(0)
            // Page 2 — Vitesses de montée
            page2_climbingRates.tag(1)
            // Page 3 — Durée + D+
            page3_durationElevation.tag(2)
            // Page 4 — Contrôles
            page4_controls.tag(3)
        }
        .tabViewStyle(.verticalPage)
        .onChange(of: currentPage) { _, _ in
            WKInterfaceDevice.current().play(.click)
        }
        .onReceive(timer) { _ in
            if !isPaused {
                duration = Date.now.timeIntervalSince(startDate) - totalPausedTime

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
        .onChange(of: healthKitManager.isPaused) { _, newValue in
            if newValue {
                pauseStartTime = Date.now
                locationManager.pauseTracking()
            } else {
                if let start = pauseStartTime {
                    totalPausedTime += Date.now.timeIntervalSince(start)
                    pauseStartTime = nil
                }
                locationManager.resumeTracking()
            }
        }
    }

    // MARK: - Page 1 : FC + Altitude

    private var page1_mainStats: some View {
        VStack(spacing: 0) {
            // Indicateur GPS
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
        }
        .padding(.horizontal, 4)
    }

    // MARK: - Page 2 : Vitesses de montée

    private var page2_climbingRates: some View {
        VStack(spacing: 0) {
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
        }
        .padding(.horizontal, 4)
    }

    // MARK: - Page 3 : Durée + D+

    private var page3_durationElevation: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 0)

            // Durée
            VStack(spacing: 4) {
                Text("DURÉE")
                    .font(.system(size: 10, weight: .regular))
                    .foregroundStyle(.secondary)
                    .textCase(.uppercase)

                Text(formatDurationShort(duration))
                    .font(.system(size: 70, weight: .light, design: .rounded))
                    .foregroundStyle(.green)
                    .monospacedDigit()
            }

            Spacer(minLength: 0)

            Divider()

            Spacer(minLength: 0)

            // D+
            VStack(spacing: 4) {
                Text("D+")
                    .font(.system(size: 10, weight: .regular))
                    .foregroundStyle(.secondary)
                    .textCase(.uppercase)

                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text("+\(elevationGain)")
                        .font(.system(size: 70, weight: .light, design: .rounded))
                        .foregroundStyle(.blue)
                        .monospacedDigit()
                        .contentTransition(.numericText())

                    Text("m")
                        .font(.system(size: 13, weight: .regular))
                        .foregroundStyle(.secondary)
                }
            }

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 4)
    }

    // MARK: - Page 4 : Contrôles

    private var page4_controls: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 0)

            // Statut
            Text(isPaused ? "PAUSE" : "ACTIF")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(isPaused ? .orange : .green)
                .textCase(.uppercase)

            // Durée
            Text(formatDuration(duration))
                .font(.system(size: 52, weight: .light, design: .rounded))
                .foregroundStyle(.white)
                .monospacedDigit()
                .padding(.top, 2)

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
    
    
    // MARK: - Helpers
    private func formatDuration(_ seconds: TimeInterval) -> String {
        let hours = Int(seconds) / 3600
        let minutes = (Int(seconds) % 3600) / 60
        let secs = Int(seconds) % 60
        return String(format: "%d:%02d:%02d", hours, minutes, secs)
    }

    private func formatDurationShort(_ seconds: TimeInterval) -> String {
        let hours = Int(seconds) / 3600
        let minutes = (Int(seconds) % 3600) / 60
        return String(format: "%d:%02d", hours, minutes)
    }
    
    // MARK: - Actions
    
    private func togglePause() {
        if healthKitManager.isPaused {
            healthKitManager.resumeWorkoutSession()
            locationManager.resumeTracking()
        } else {
            healthKitManager.pauseWorkoutSession()
            locationManager.pauseTracking()
        }
        // L'état isPaused sera mis à jour par le delegate HKWorkoutSessionDelegate
    }
    
    private func endActivity() {
        // Arrêter le tracking GPS
        locationManager.stopTracking()

        // Calculer la FC moyenne
        let averageHR = heartRateSamples > 0 ? Int(heartRateSum / Double(heartRateSamples)) : 0

        // Créer les données du workout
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

        // Terminer la session HealthKit et sauvegarder le workout + route GPS
        Task {
            await healthKitManager.endWorkoutSession(locations: locationManager.locationPoints)
            print("✅ Session terminée avec \(locationManager.locationPoints.count) points GPS")
        }

        // Appeler le callback avec les données
        onEnd(workoutData)
    }
}

#Preview {
    MainActivityView(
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

