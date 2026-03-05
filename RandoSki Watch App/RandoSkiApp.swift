//
//  RandoSkiApp.swift
//  RandoSki Watch App
//
//  Created by Romain DEMOUSTIER on 15/02/2026.
//

import SwiftUI

@main
struct RandoSki_Watch_AppApp: App {
    @Environment(\.scenePhase) private var scenePhase
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .onChange(of: scenePhase) { oldPhase, newPhase in
            handleScenePhaseChange(from: oldPhase, to: newPhase)
        }
    }
    
    /// Gère les changements de phase de l'application pour réagir aux demandes du système
    private func handleScenePhaseChange(from oldPhase: ScenePhase, to newPhase: ScenePhase) {
        let healthKitManager = HealthKitManager.shared
        let locationManager = LocationManager.shared
        
        switch newPhase {
        case .active:
            print("🟢 App ACTIVE - Retour au premier plan")
            // L'app revient au premier plan
            // Si le workout était en pause, il reste en pause (l'utilisateur décide)
            // Si le workout était actif, il reprend automatiquement
            
            if healthKitManager.isWorkoutActive && !healthKitManager.isPaused {
                print("✅ Workout actif - Reprise automatique du GPS")
                // S'assurer que le GPS reprend si nécessaire
                if locationManager.isTracking && !locationManager.isSearchingForSignal {
                    locationManager.resumeTracking()
                }
            }
            
        case .inactive:
            print("🟡 App INACTIVE - Transition en cours")
            // État transitoire (ex: notification affichée par-dessus)
            // NE PAS mettre en pause - c'est temporaire
            
        case .background:
            print("🔵 App en ARRIÈRE-PLAN - Workout continue")
            // L'app passe en arrière-plan (Digital Crown appuyé)
            // ✅ Le workout CONTINUE grâce aux background modes :
            //    - workout-processing (dans Info.plist)
            //    - HKWorkoutSession active
            //    - Location updates (allowsBackgroundLocationUpdates = true)
            
            if healthKitManager.isWorkoutActive {
                print("✅ Workout actif en arrière-plan - GPS continue")
                print("📍 Background location: \(locationManager.isTracking)")
            }
            
        @unknown default:
            print("⚠️ Phase de scène inconnue: \(newPhase)")
        }
        
        // Log pour diagnostic
        print("📱 Transition: \(phaseDescription(oldPhase)) → \(phaseDescription(newPhase))")
    }
    
    /// Convertit une ScenePhase en description lisible
    private func phaseDescription(_ phase: ScenePhase) -> String {
        switch phase {
        case .active: return "active"
        case .inactive: return "inactive"
        case .background: return "background"
        @unknown default: return "unknown"
        }
    }
}


