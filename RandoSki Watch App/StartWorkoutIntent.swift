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
        // L'app s'ouvre — l'utilisateur démarre manuellement
        // Après le démarrage, le bouton Action sert à mettre en pause
        return .result(actionButtonIntent: RandoSkiPauseWorkoutIntent())
    }
}

// MARK: - Pause Workout Intent

struct RandoSkiPauseWorkoutIntent: PauseWorkoutIntent {
    static var title: LocalizedStringResource = "Pause RandoSki"

    func perform() async throws -> some IntentResult {
        await MainActor.run {
            HealthKitManager.shared.pauseWorkoutSession()
            LocationManager.shared.pauseTracking()
        }
        return .result(actionButtonIntent: RandoSkiResumeWorkoutIntent())
    }
}

// MARK: - Resume Workout Intent

struct RandoSkiResumeWorkoutIntent: ResumeWorkoutIntent {
    static var title: LocalizedStringResource = "Reprendre RandoSki"

    func perform() async throws -> some IntentResult {
        await MainActor.run {
            HealthKitManager.shared.resumeWorkoutSession()
            LocationManager.shared.resumeTracking()
        }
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
