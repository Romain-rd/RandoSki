//
//  StartWorkoutIntent.swift
//  RandoSki Watch App
//
//  Created by Romain DEMOUSTIER on 15/02/2026.
//

import AppIntents

// MARK: - Workout Style (AppEnum)

enum RandoSkiWorkoutStyle: String, AppEnum {
    case skiDeRando = "skiDeRando"

    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Type d'activité"

    static var caseDisplayRepresentations: [RandoSkiWorkoutStyle: DisplayRepresentation] = [
        .skiDeRando: DisplayRepresentation(
            title: "Ski de Rando",
            image: .init(systemName: "figure.skiing.downhill")
        )
    ]
}

// MARK: - Start Workout Intent

/// Pour que le bouton Action fonctionne, l'app doit avoir `workout-processing`
/// dans `WKBackgroundModes`, et `workoutStyle` doit être un `@Parameter`.
struct RandoSkiStartWorkoutIntent: StartWorkoutIntent {

    static var title: LocalizedStringResource = "Démarrer RandoSki"

    static var openAppWhenRun: Bool { true }

    @Parameter(title: "Activité")
    var workoutStyle: RandoSkiWorkoutStyle

    init() {
        self.workoutStyle = .skiDeRando
    }

    init(style: RandoSkiWorkoutStyle) {
        self.workoutStyle = style
    }

    static var suggestedWorkouts: [RandoSkiStartWorkoutIntent] {
        [
            RandoSkiStartWorkoutIntent(style: .skiDeRando)
        ]
    }

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(
            title: "Ski de Rando",
            image: .init(systemName: "figure.skiing.downhill")
        )
    }

    func perform() async throws -> some IntentResult {
        print("🎯 Intent Démarrage reçu")
        
        // ✅ IMPORTANT : Démarrer la session AVANT de retourner
        // pour que le système puisse enregistrer la session pour le bouton Action
        do {
            try await HealthKitManager.shared.startWorkoutSession()
            print("✅ Session HealthKit démarrée")
            
            // Démarrer aussi le GPS
            await MainActor.run {
                LocationManager.shared.startTracking()
                print("✅ GPS démarré")
            }
            
            // ⏱️ IMPORTANT : Attendre plus longtemps pour que la session s'enregistre
            // Le message "Got no sessions back" apparaît car le système cherche trop tôt
            try await Task.sleep(nanoseconds: 1_500_000_000) // 1.5 secondes
            
            print("✅ Intent Démarrage prêt - Bouton Action configuré pour Pause")
            
        } catch {
            print("❌ Erreur démarrage session: \(error.localizedDescription)")
            throw error
        }
        
        // L'app s'ouvre et la session est active
        // Le bouton Action sert maintenant à mettre en pause
        return .result(actionButtonIntent: RandoSkiPauseWorkoutIntent())
    }
}

// MARK: - Pause Workout Intent

struct RandoSkiPauseWorkoutIntent: PauseWorkoutIntent {
    static var title: LocalizedStringResource = "Pause RandoSki"

    func perform() async throws -> some IntentResult {
        print("🎮 Intent Pause reçu du bouton Action")
        
        // Exécuter la pause en arrière-plan (ne pas bloquer watchOS)
        Task { @MainActor in
            print("⏸️ Exécution de la pause...")
            HealthKitManager.shared.pauseWorkoutSession()
            LocationManager.shared.pauseTracking()
            print("✅ Pause exécutée")
        }
        
        print("✅ Intent Pause répondu au système")
        
        // ✅ IMPORTANT : Retourner la réponse IMMÉDIATEMENT au système
        // pour éviter le timeout de 2 minutes
        return .result(actionButtonIntent: RandoSkiResumeWorkoutIntent())
    }
}

// MARK: - Resume Workout Intent

struct RandoSkiResumeWorkoutIntent: ResumeWorkoutIntent {
    static var title: LocalizedStringResource = "Reprendre RandoSki"

    func perform() async throws -> some IntentResult {
        print("🎮 Intent Reprise reçu du bouton Action")
        
        // Exécuter la reprise en arrière-plan (ne pas bloquer watchOS)
        Task { @MainActor in
            print("▶️ Exécution de la reprise...")
            HealthKitManager.shared.resumeWorkoutSession()
            LocationManager.shared.resumeTracking()
            print("✅ Reprise exécutée")
        }
        
        print("✅ Intent Reprise répondu au système")
        
        // ✅ IMPORTANT : Retourner la réponse IMMÉDIATEMENT au système
        return .result(actionButtonIntent: RandoSkiPauseWorkoutIntent())
    }
}

// MARK: - App Shortcuts Provider

struct RandoSkiAppShortcuts: AppShortcutsProvider {
    static var shortcutTileColor: ShortcutTileColor { .orange }

    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: RandoSkiStartWorkoutIntent(),
            phrases: [
                "Démarrer \(.applicationName)",
                "Lance \(.applicationName)",
                "Ski de rando avec \(.applicationName)"
            ],
            shortTitle: "Ski de Rando",
            systemImageName: "figure.skiing.downhill"
        )
    }
}
