//
//  HealthKitManager.swift
//  RandoSki Watch App
//
//  Created by Romain DEMOUSTIER on 15/02/2026.
//

import Foundation
import HealthKit
import CoreLocation

@Observable
class HealthKitManager {
    private let healthStore = HKHealthStore()
    
    var heartRate: Double = 0
    var activeEnergyBurned: Double = 0
    var isAuthorized = false
    
    private var heartRateQuery: HKQuery?
    private var routeBuilder: HKWorkoutRouteBuilder?
    
    // Mode économie d'énergie pour longues sorties
    var isLowPowerMode = true // Actif par défaut pour ski de rando
    private var lastHeartRateUpdate = Date()
    private let lowPowerUpdateInterval: TimeInterval = 30 // 30 secondes au lieu de temps réel
    
    init() {
        Task {
            await requestAuthorization()
        }
    }
    
    // MARK: - Authorization
    
    func requestAuthorization() async {
        guard HKHealthStore.isHealthDataAvailable() else {
            print("HealthKit n'est pas disponible sur cet appareil")
            await MainActor.run {
                isAuthorized = false
            }
            return
        }
        
        let typesToRead: Set<HKObjectType> = [
            HKObjectType.quantityType(forIdentifier: .heartRate)!,
            HKObjectType.quantityType(forIdentifier: .activeEnergyBurned)!,
            HKObjectType.quantityType(forIdentifier: .distanceWalkingRunning)!,
            HKObjectType.quantityType(forIdentifier: .stepCount)!
        ]
        
        let typesToShare: Set<HKSampleType> = [
            HKObjectType.workoutType(),
            HKObjectType.quantityType(forIdentifier: .heartRate)!,
            HKObjectType.quantityType(forIdentifier: .activeEnergyBurned)!,
            HKObjectType.quantityType(forIdentifier: .distanceWalkingRunning)!,
            HKSeriesType.workoutRoute() // Ajout pour enregistrer les routes GPS
        ]
        
        do {
            try await healthStore.requestAuthorization(toShare: typesToShare, read: typesToRead)
            
            // Vérifier le statut d'autorisation pour la fréquence cardiaque
            let heartRateType = HKObjectType.quantityType(forIdentifier: .heartRate)!
            let authStatus = healthStore.authorizationStatus(for: heartRateType)
            
            await MainActor.run {
                // Considérer comme autorisé si le statut n'est pas "notDetermined"
                // Car HealthKit ne permet pas de vérifier explicitement si l'accès est accordé
                isAuthorized = (authStatus != .notDetermined)
                print("✅ HealthKit autorisé - Statut: \(authStatus.rawValue)")
            }
        } catch {
            print("❌ Erreur d'autorisation HealthKit: \(error.localizedDescription)")
            await MainActor.run {
                isAuthorized = false
            }
        }
    }
    
    // MARK: - Heart Rate Monitoring
    
    func startHeartRateMonitoring() {
        guard isAuthorized else {
            print("⚠️ HealthKit n'est pas autorisé")
            return
        }
        
        let heartRateType = HKObjectType.quantityType(forIdentifier: .heartRate)!
        
        // Créer une query qui met à jour en temps réel
        let query = HKAnchoredObjectQuery(
            type: heartRateType,
            predicate: nil,
            anchor: nil,
            limit: HKObjectQueryNoLimit
        ) { [weak self] query, samples, deletedObjects, anchor, error in
            self?.processHeartRateSamples(samples)
        }
        
        // Gestion des mises à jour
        query.updateHandler = { [weak self] query, samples, deletedObjects, anchor, error in
            self?.processHeartRateSamples(samples)
        }
        
        heartRateQuery = query
        healthStore.execute(query)
        
        print("🫀 Monitoring de la fréquence cardiaque démarré")
    }
    
    func stopHeartRateMonitoring() {
        if let query = heartRateQuery {
            healthStore.stop(query)
            heartRateQuery = nil
            print("🛑 Monitoring de la fréquence cardiaque arrêté")
        }
    }
    
    private func processHeartRateSamples(_ samples: [HKSample]?) {
        guard let samples = samples as? [HKQuantitySample],
              let mostRecentSample = samples.last else {
            return
        }
        
        // Mode économie d'énergie : Limiter la fréquence des mises à jour
        if isLowPowerMode {
            let timeSinceLastUpdate = Date().timeIntervalSince(lastHeartRateUpdate)
            guard timeSinceLastUpdate >= lowPowerUpdateInterval else {
                // Ignorer cette mise à jour, trop tôt
                return
            }
            lastHeartRateUpdate = Date()
        }
        
        let heartRateUnit = HKUnit.count().unitDivided(by: .minute())
        let value = mostRecentSample.quantity.doubleValue(for: heartRateUnit)
        
        DispatchQueue.main.async { [weak self] in
            self?.heartRate = value
            print("💓 FC: \(Int(value)) bpm")
        }
    }
    
    // Active/désactive le mode économie d'énergie
    func setLowPowerMode(_ enabled: Bool) {
        isLowPowerMode = enabled
        if enabled {
            print("🔋 Mode économie activé : FC mise à jour toutes les 30s")
        } else {
            print("⚡ Mode normal : FC en temps réel")
        }
    }
    
    // MARK: - Workout Session
    
    // MARK: - GPS Route Tracking
    
    /// Démarre l'enregistrement de la route GPS
    func startRouteBuilder() {
        routeBuilder = HKWorkoutRouteBuilder(healthStore: healthStore, device: .local())
        print("🗺️ HKWorkoutRouteBuilder créé - Prêt à enregistrer la trace GPS")
    }
    
    /// Ajoute des points GPS à la route en cours
    func addRouteData(_ locations: [CLLocation]) async throws {
        guard let builder = routeBuilder else {
            print("⚠️ Pas de routeBuilder actif")
            return
        }
        
        guard !locations.isEmpty else {
            return
        }
        
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            builder.insertRouteData(locations) { success, error in
                if let error = error {
                    print("❌ Erreur ajout points GPS: \(error.localizedDescription)")
                    continuation.resume(throwing: error)
                } else {
                    print("✅ \(locations.count) points GPS ajoutés à la route")
                    continuation.resume()
                }
            }
        }
    }
    
    /// Finalise la route GPS et l'associe au workout
    func finishRoute(workout: HKWorkout) async throws {
        guard let builder = routeBuilder else {
            print("⚠️ Pas de routeBuilder à finaliser")
            return
        }
        
        let route = try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<HKWorkoutRoute, Error>) in
            builder.finishRoute(with: workout, metadata: nil) { route, error in
                if let error = error {
                    print("❌ Erreur finalisation route: \(error.localizedDescription)")
                    continuation.resume(throwing: error)
                } else if let route = route {
                    print("✅ Route GPS finalisée et associée au workout")
                    continuation.resume(returning: route)
                } else {
                    continuation.resume(throwing: NSError(domain: "HealthKitManager", code: -2, userInfo: [NSLocalizedDescriptionKey: "Route is nil"]))
                }
            }
        }
        
        routeBuilder = nil
        print("🗺️ Route GPS sauvegardée: \(route)")
    }
    
    func saveWorkout(
        start: Date,
        end: Date,
        duration: TimeInterval,
        distance: Double,
        elevationGain: Double,
        calories: Double,
        locations: [CLLocation] = [] // Ajout des locations GPS
    ) async throws {
        // Utiliser HKWorkoutBuilder (moderne, recommandé depuis watchOS 10)
        let configuration = HKWorkoutConfiguration()
        configuration.activityType = .snowSports // Catégorie générique pour ski de randonnée
        
        let builder = HKWorkoutBuilder(healthStore: healthStore, configuration: configuration, device: .local())
        
        // Démarrer la session de construction
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            builder.beginCollection(withStart: start) { success, error in
                if let error = error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume()
                }
            }
        }
        
        // Ajouter les métadonnées
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            builder.addMetadata([
                HKMetadataKeyElevationAscended: HKQuantity(unit: .meter(), doubleValue: elevationGain)
            ]) { success, error in
                if let error = error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume()
                }
            }
        }
        
        // Ajouter les échantillons d'énergie
        if calories > 0 {
            let energyType = HKQuantityType(.activeEnergyBurned)
            let energyQuantity = HKQuantity(unit: .kilocalorie(), doubleValue: calories)
            let energySample = HKQuantitySample(
                type: energyType,
                quantity: energyQuantity,
                start: start,
                end: end
            )
            try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
                builder.add([energySample]) { success, error in
                    if let error = error {
                        continuation.resume(throwing: error)
                    } else {
                        continuation.resume()
                    }
                }
            }
        }
        
        // Ajouter les échantillons de distance
        if distance > 0 {
            let distanceType = HKQuantityType(.distanceWalkingRunning)
            let distanceQuantity = HKQuantity(unit: .meter(), doubleValue: distance * 1000)
            let distanceSample = HKQuantitySample(
                type: distanceType,
                quantity: distanceQuantity,
                start: start,
                end: end
            )
            try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
                builder.add([distanceSample]) { success, error in
                    if let error = error {
                        continuation.resume(throwing: error)
                    } else {
                        continuation.resume()
                    }
                }
            }
        }
        
        // Terminer la collection
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            builder.endCollection(withEnd: end) { success, error in
                if let error = error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume()
                }
            }
        }
        
        // Finaliser le workout
        let workout = try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<HKWorkout, Error>) in
            builder.finishWorkout { workout, error in
                if let error = error {
                    continuation.resume(throwing: error)
                } else if let workout = workout {
                    continuation.resume(returning: workout)
                } else {
                    continuation.resume(throwing: NSError(domain: "HealthKitManager", code: -1, userInfo: [NSLocalizedDescriptionKey: "Workout is nil"]))
                }
            }
        }
        
        print("✅ Workout sauvegardé dans HealthKit: \(workout)")
        
        // Ajouter la route GPS si disponible
        if !locations.isEmpty {
            print("🗺️ Ajout de \(locations.count) points GPS au workout...")
            
            // Créer un nouveau routeBuilder pour ce workout
            let workoutRouteBuilder = HKWorkoutRouteBuilder(healthStore: healthStore, device: .local())
            
            // Ajouter tous les points GPS
            try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
                workoutRouteBuilder.insertRouteData(locations) { success, error in
                    if let error = error {
                        print("❌ Erreur ajout points GPS: \(error.localizedDescription)")
                        continuation.resume(throwing: error)
                    } else {
                        print("✅ Points GPS ajoutés à la route")
                        continuation.resume()
                    }
                }
            }
            
            // Finaliser la route GPS
            let route = try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<HKWorkoutRoute, Error>) in
                workoutRouteBuilder.finishRoute(with: workout, metadata: nil) { route, error in
                    if let error = error {
                        print("❌ Erreur finalisation route: \(error.localizedDescription)")
                        continuation.resume(throwing: error)
                    } else if let route = route {
                        print("✅ Route GPS finalisée et liée au workout")
                        continuation.resume(returning: route)
                    } else {
                        continuation.resume(throwing: NSError(domain: "HealthKitManager", code: -2, userInfo: [NSLocalizedDescriptionKey: "Route is nil"]))
                    }
                }
            }
            
            print("🗺️ Trace GPS sauvegardée: \(route)")
        } else {
            print("⚠️ Aucun point GPS à sauvegarder")
        }
    }
}
