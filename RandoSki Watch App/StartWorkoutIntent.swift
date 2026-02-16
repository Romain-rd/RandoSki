//
//  StartWorkoutIntent.swift
//  RandoSki Watch App
//
//  Created by Romain DEMOUSTIER on 15/02/2026.
//

import AppIntents
import SwiftUI

@available(iOS 16.0, watchOS 9.0, *)
struct StartWorkoutIntent: AppIntent {
    static var title: LocalizedStringResource = "Démarrer RandoSki"
    static var description = IntentDescription("Lance une session de ski/randonnée")
    
    static var openAppWhenRun: Bool = true
    
    func perform() async throws -> some IntentResult {
        // Ouvre directement l'app
        return .result()
    }
}

// Configuration pour le bouton Action et Siri
@available(iOS 16.0, watchOS 9.0, *)
struct RandoSkiAppShortcut: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: StartWorkoutIntent(),
            phrases: [
                "Démarrer \(.applicationName)",
                "Lance \(.applicationName)",
                "Ouvre \(.applicationName)"
            ],
            shortTitle: "Démarrer",
            systemImageName: "figure.skiing.downhill"
        )
    }
    
    static var shortcutTileColor: ShortcutTileColor {
        .orange
    }
}

