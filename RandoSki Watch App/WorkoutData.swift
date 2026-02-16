//
//  WorkoutData.swift
//  RandoSki Watch App
//
//  Created by Romain DEMOUSTIER on 15/02/2026.
//

import Foundation

/// Modèle de données pour un workout terminé
struct WorkoutData {
    let duration: TimeInterval
    let distance: Double // en km
    let maxAltitude: Double
    let minAltitude: Double
    let maxHeartRate: Int
    let averageHeartRate: Int
    let elevationGain: Double
    let elevationLoss: Double
    let calories: Double
    let maxSpeed: Double // en km/h
    let startDate: Date
    let endDate: Date
}
