//
//  WorkoutManager.swift
//  RandoSki Watch App
//
//  Created by Romain DEMOUSTIER on 15/02/2026.
//

import Foundation
import HealthKit
import CoreLocation

/// Gestionnaire de session d'entraînement complète
@Observable
class WorkoutManager {
    let healthKitManager: HealthKitManager
    
    var startDate: Date?
    var endDate: Date?
    var isPaused = false
    var totalDuration: TimeInterval = 0
    var pauseDuration: TimeInterval = 0
    
    // Stats cumulatives
    var totalDistance: Double = 0 // en km
    var totalElevationGain: Double = 0 // en mètres
    var maxHeartRate: Int = 0
    var minHeartRate: Int = 999
    var averageHeartRate: Int = 0
    var maxAltitude: Double = 0
    var minAltitude: Double = 9999
    var estimatedCalories: Double = 0
    
    private var heartRateReadings: [Int] = []
    private var pauseStartTime: Date?
    
    init(healthKitManager: HealthKitManager) {
        self.healthKitManager = healthKitManager
    }
    
    // MARK: - Workout Control
    
    func startWorkout() {
        startDate = Date.now
        isPaused = false
        healthKitManager.startHeartRateMonitoring()
        print("🏃 Workout démarré")
    }
    
    func pauseWorkout() {
        guard !isPaused else { return }
        isPaused = true
        pauseStartTime = Date.now
        print("⏸ Workout en pause")
    }
    
    func resumeWorkout() {
        guard isPaused, let pauseStart = pauseStartTime else { return }
        isPaused = false
        let pauseTime = Date.now.timeIntervalSince(pauseStart)
        pauseDuration += pauseTime
        pauseStartTime = nil
        print("▶️ Workout repris")
    }
    
    func endWorkout() async throws {
        endDate = Date.now
        healthKitManager.stopHeartRateMonitoring()
        
        // Calculer la durée effective
        guard let start = startDate, let end = endDate else {
            throw WorkoutError.invalidDates
        }
        
        totalDuration = end.timeIntervalSince(start) - pauseDuration
        
        // Récupérer les points GPS du LocationManager (il faudra les passer en paramètre)
        // Note: Cette méthode devra être appelée avec les locations depuis la vue
        
        print("✅ Workout terminé - Prêt à sauvegarder")
    }
    
    /// Sauvegarde le workout avec les données GPS
    func saveWorkoutWithGPS(locations: [CLLocation]) async throws {
        guard let start = startDate, let end = endDate else {
            throw WorkoutError.invalidDates
        }
        
        // Sauvegarder dans HealthKit avec les locations GPS
        try await healthKitManager.saveWorkout(
            start: start,
            end: end,
            duration: totalDuration,
            distance: totalDistance,
            elevationGain: totalElevationGain,
            calories: estimatedCalories,
            locations: locations
        )
        
        print("✅ Workout sauvegardé avec \(locations.count) points GPS")
    }
    
    // MARK: - Stats Update
    
    func updateHeartRate(_ hr: Int) {
        heartRateReadings.append(hr)
        maxHeartRate = max(maxHeartRate, hr)
        minHeartRate = min(minHeartRate, hr)
        
        if !heartRateReadings.isEmpty {
            let sum = heartRateReadings.reduce(0, +)
            averageHeartRate = sum / heartRateReadings.count
        }
    }
    
    func updateAltitude(_ altitude: Double) {
        maxAltitude = max(maxAltitude, altitude)
        minAltitude = min(minAltitude, altitude)
    }
    
    func updateDistance(_ distance: Double) {
        totalDistance = distance
    }
    
    func updateElevationGain(_ gain: Double) {
        totalElevationGain = gain
    }
    
    func estimateCalories() {
        // Formule simplifiée : dénivelé * poids moyen * facteur
        // Pour le ski de randonnée : environ 0.5 kcal par mètre de dénivelé pour 70kg
        let caloriesFromElevation = totalElevationGain * 0.5
        
        // Ajout d'une base selon la durée (5 kcal/min en moyenne)
        let caloriesFromDuration = (totalDuration / 60.0) * 5.0
        
        estimatedCalories = caloriesFromElevation + caloriesFromDuration
    }
    
    // MARK: - Reset
    
    func reset() {
        startDate = nil
        endDate = nil
        isPaused = false
        totalDuration = 0
        pauseDuration = 0
        totalDistance = 0
        totalElevationGain = 0
        maxHeartRate = 0
        minHeartRate = 999
        averageHeartRate = 0
        maxAltitude = 0
        minAltitude = 9999
        estimatedCalories = 0
        heartRateReadings = []
        pauseStartTime = nil
    }
}

enum WorkoutError: Error {
    case invalidDates
}
