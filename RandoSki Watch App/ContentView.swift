//
//
//  ContentView.swift
//  RandoSki Watch App
//
//  Created by Romain DEMOUSTIER on 15/02/2026.
//

import SwiftUI
import AppIntents

enum WorkoutState {
    case preActivity
    case active
}

struct ContentView: View {
    @State private var workoutState: WorkoutState = .preActivity
    @State private var healthKitManager = HealthKitManager.shared
    @State private var locationManager = LocationManager.shared
    @State private var startDate: Date?
    
    var body: some View {
        Group {
            switch workoutState {
            case .preActivity:
                PreActivityView(
                    healthKitManager: healthKitManager,
                    locationManager: locationManager
                ) {
                    // Démarrer la session workout HealthKit et le tracking GPS
                    Task {
                        do {
                            try await healthKitManager.startWorkoutSession()
                            startDate = Date.now
                            locationManager.startTracking()
                            workoutState = .active
                        } catch {
                            print("❌ Erreur démarrage session: \(error.localizedDescription)")
                        }
                    }
                }
                
            case .active:
                MainActivityView(
                    locationManager: locationManager,
                    healthKitManager: healthKitManager,
                    startDate: startDate ?? Date.now,
                    onPause: {
                        // Plus nécessaire, la pause est gérée dans MainActivityView
                    },
                    onEnd: { data in
                        // Réinitialiser pour une nouvelle session
                        self.startDate = nil
                        workoutState = .preActivity
                    }
                )
            }
        }
        .ignoresSafeArea(.all) // Maximise l'espace disponible
        .onAppear {
            // Demander les autorisations au lancement
            Task {
                await healthKitManager.requestAuthorization()
                locationManager.requestAuthorization()
            }
        }
    }
}

#Preview {
    ContentView()
}
