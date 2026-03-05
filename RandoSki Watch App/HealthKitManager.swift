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
class HealthKitManager: NSObject {
    static let shared = HealthKitManager()

    let healthStore = HKHealthStore()

    // Données collectées en temps réel par le builder
    var heartRate: Double = 0
    var activeEnergyBurned: Double = 0
    var totalDistance: Double = 0 // en mètres
    var isAuthorized = false

    // État de la session
    var isWorkoutActive = false
    var isPaused = false

    // Session et builder
    private var workoutSession: HKWorkoutSession?
    private var workoutBuilder: HKLiveWorkoutBuilder?
    private var routeBuilder: HKWorkoutRouteBuilder?

    override init() {
        super.init()
        Task {
            await requestAuthorization()
            await recoverOrEndStaleSession()
        }
    }

    // MARK: - Session Recovery

    /// Récupère et termine toute session orpheline d'un précédent lancement
    private func recoverOrEndStaleSession() async {
        do {
            let session = try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<HKWorkoutSession?, Error>) in
                healthStore.recoverActiveWorkoutSession { session, error in
                    if let error = error {
                        continuation.resume(throwing: error)
                    } else {
                        continuation.resume(returning: session)
                    }
                }
            }

            if let session = session {
                print("⚠️ Session orpheline récupérée — terminaison en cours...")
                session.end()

                // Terminer le builder associé si possible
                let builder = session.associatedWorkoutBuilder()
                do {
                    try await builder.endCollection(at: Date())
                    _ = try await builder.finishWorkout()
                    print("✅ Session orpheline terminée et workout sauvegardé")
                } catch {
                    // Si le builder est aussi en erreur, on ignore — la session est terminée
                    print("⚠️ Builder orphelin en erreur (ignoré): \(error.localizedDescription)")
                }
            } else {
                print("✅ Aucune session orpheline à récupérer")
            }
        } catch {
            print("ℹ️ Pas de session à récupérer: \(error.localizedDescription)")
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
            HKSeriesType.workoutRoute()
        ]

        do {
            try await healthStore.requestAuthorization(toShare: typesToShare, read: typesToRead)

            // Vérifier l'autorisation d'écriture pour le type workout (le plus critique)
            let workoutAuthStatus = healthStore.authorizationStatus(for: HKObjectType.workoutType())

            await MainActor.run {
                // .sharingAuthorized (2) = autorisé
                // .sharingDenied (1) = refusé ou pas encore demandé
                // .notDetermined (0) = pas encore demandé
                isAuthorized = (workoutAuthStatus == .sharingAuthorized)

                if isAuthorized {
                    print("✅ HealthKit autorisé (workout sharing: authorized)")
                } else {
                    print("❌ HealthKit NON autorisé — workout sharing statut: \(workoutAuthStatus.rawValue) (0=notDetermined, 1=denied, 2=authorized)")
                    print("💡 L'utilisateur doit autoriser RandoSki dans : Watch > Santé > Apps > RandoSki")
                }
            }
        } catch {
            print("❌ Erreur d'autorisation HealthKit: \(error.localizedDescription)")
            await MainActor.run {
                isAuthorized = false
            }
        }
    }

    // MARK: - Workout Session Lifecycle

    /// Démarre une session d'exercice HKWorkoutSession avec collecte automatique des données
    func startWorkoutSession() async throws {
        guard !isWorkoutActive else {
            print("⚠️ Session déjà active")
            return
        }

        let configuration = HKWorkoutConfiguration()
        configuration.activityType = .snowSports
        configuration.locationType = .outdoor

        let session = try HKWorkoutSession(healthStore: healthStore, configuration: configuration)
        let builder = session.associatedWorkoutBuilder()

        // Assigner les delegates
        session.delegate = self
        builder.delegate = self

        // Configurer la collecte automatique des données capteurs
        builder.dataSource = HKLiveWorkoutDataSource(healthStore: healthStore, workoutConfiguration: configuration)

        // Démarrer la route GPS
        routeBuilder = HKWorkoutRouteBuilder(healthStore: healthStore, device: .local())

        // Démarrer la session et attendre que la collecte démarre
        let startDate = Date()
        session.startActivity(with: startDate)
        try await builder.beginCollection(at: startDate)

        // Stocker les références APRÈS le succès de beginCollection
        self.workoutSession = session
        self.workoutBuilder = builder
        isWorkoutActive = true
        isPaused = false
        print("🏔️ Session workout démarrée - Sports de neige")
        print("✅ Collecte de données démarrée")
    }

    /// Met en pause la session d'exercice
    func pauseWorkoutSession() {
        guard let session = workoutSession else {
            print("⚠️ Impossible de mettre en pause : pas de session active")
            return
        }
        
        guard isWorkoutActive && !isPaused else {
            print("⚠️ Session déjà en pause ou inactive")
            return
        }
        
        print("⏸️ Demande de pause de la session workout...")
        session.pause()
        // L'état sera mis à jour via HKWorkoutSessionDelegate
    }

    /// Reprend la session d'exercice
    func resumeWorkoutSession() {
        guard let session = workoutSession else {
            print("⚠️ Impossible de reprendre : pas de session active")
            return
        }
        
        guard isWorkoutActive && isPaused else {
            print("⚠️ Session n'est pas en pause ou inactive")
            return
        }
        
        print("▶️ Demande de reprise de la session workout...")
        session.resume()
        // L'état sera mis à jour via HKWorkoutSessionDelegate
    }

    /// Termine la session, sauvegarde le workout et la route GPS
    func endWorkoutSession(locations: [CLLocation]) async {
        guard let session = workoutSession, let builder = workoutBuilder else {
            print("⚠️ Pas de session active à terminer")
            return
        }

        // 1. Terminer la session (AVANT le builder)
        session.end()

        do {
            // 2. Terminer la collecte (API async native)
            try await builder.endCollection(at: Date())

            // 3. Finaliser le workout (API async native)
            guard let workout = try await builder.finishWorkout() else {
                print("❌ finishWorkout a retourné nil")
                return
            }
            print("✅ Workout sauvegardé dans HealthKit: \(workout)")

            // 4. Sauvegarder la route GPS
            if !locations.isEmpty {
                try await saveRoute(for: workout, locations: locations)
            } else {
                print("⚠️ Aucun point GPS à sauvegarder")
            }

        } catch {
            print("❌ Erreur fin de session: \(error.localizedDescription)")
        }

        // Nettoyer
        workoutSession = nil
        workoutBuilder = nil
        routeBuilder = nil
        isWorkoutActive = false
        isPaused = false

        // Réinitialiser les données
        await MainActor.run {
            heartRate = 0
            activeEnergyBurned = 0
            totalDistance = 0
        }

        print("🏁 Session workout terminée et nettoyée")
    }

    // MARK: - GPS Route Tracking

    /// Ajoute des points GPS à la route en cours
    func addRouteData(_ locations: [CLLocation]) async throws {
        guard let builder = routeBuilder else {
            print("⚠️ Pas de routeBuilder actif")
            return
        }

        guard !locations.isEmpty else { return }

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

    /// Sauvegarde la route GPS et l'associe au workout
    private func saveRoute(for workout: HKWorkout, locations: [CLLocation]) async throws {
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
    }
}

// MARK: - HKWorkoutSessionDelegate

extension HealthKitManager: HKWorkoutSessionDelegate {
    /// Appelé automatiquement par HealthKit lors de changements d'état
    /// Détecte TOUTES les pauses : bouton Action, appels entrants, interruptions système, etc.
    func workoutSession(_ workoutSession: HKWorkoutSession, didChangeTo toState: HKWorkoutSessionState, from fromState: HKWorkoutSessionState, date: Date) {
        DispatchQueue.main.async { [weak self] in
            // Log détaillé pour diagnostic
            let fromStateStr = self?.stateDescription(fromState) ?? "unknown"
            let toStateStr = self?.stateDescription(toState)
            print("🔄 Changement d'état workout: \(fromStateStr) → \(toStateStr ?? "unknown")")
            
            switch toState {
            case .running:
                self?.isPaused = false
                print("▶️ Session état: RUNNING (workout actif)")
                
            case .paused:
                self?.isPaused = true
                print("⏸️ Session état: PAUSED (pause système ou manuelle)")
                
            case .ended:
                self?.isPaused = false
                self?.isWorkoutActive = false
                print("🏁 Session état: ENDED (workout terminé)")
                
            case .prepared:
                print("🔧 Session état: PREPARED (en préparation)")
                
            case .stopped:
                self?.isWorkoutActive = false
                print("🛑 Session état: STOPPED (arrêté)")
                
            @unknown default:
                print("⚠️ Session état inconnu: \(toState.rawValue)")
            }
        }
    }

    func workoutSession(_ workoutSession: HKWorkoutSession, didFailWithError error: Error) {
        print("❌ Erreur session workout: \(error.localizedDescription)")
        DispatchQueue.main.async { [weak self] in
            // Marquer comme inactif en cas d'erreur
            self?.isWorkoutActive = false
            self?.isPaused = false
        }
    }
    
    /// Convertit un état HKWorkoutSessionState en description lisible
    private func stateDescription(_ state: HKWorkoutSessionState) -> String {
        switch state {
        case .notStarted: return "notStarted"
        case .prepared: return "prepared"
        case .running: return "running"
        case .paused: return "paused"
        case .stopped: return "stopped"
        case .ended: return "ended"
        @unknown default: return "unknown(\(state.rawValue))"
        }
    }
}

// MARK: - HKLiveWorkoutBuilderDelegate

extension HealthKitManager: HKLiveWorkoutBuilderDelegate {
    func workoutBuilderDidCollectEvent(_ workoutBuilder: HKLiveWorkoutBuilder) {
        // Événements de pause/resume collectés automatiquement
        print("📊 Événement workout collecté")
    }

    func workoutBuilder(_ workoutBuilder: HKLiveWorkoutBuilder, didCollectDataOf collectedTypes: Set<HKSampleType>) {
        for type in collectedTypes {
            guard let quantityType = type as? HKQuantityType else { continue }
            let statistics = workoutBuilder.statistics(for: quantityType)

            DispatchQueue.main.async { [weak self] in
                switch quantityType {
                case HKQuantityType(.heartRate):
                    let hrUnit = HKUnit.count().unitDivided(by: .minute())
                    let value = statistics?.mostRecentQuantity()?.doubleValue(for: hrUnit) ?? 0
                    self?.heartRate = value

                case HKQuantityType(.activeEnergyBurned):
                    let energyUnit = HKUnit.kilocalorie()
                    let value = statistics?.sumQuantity()?.doubleValue(for: energyUnit) ?? 0
                    self?.activeEnergyBurned = value

                case HKQuantityType(.distanceWalkingRunning):
                    let distanceUnit = HKUnit.meter()
                    let value = statistics?.sumQuantity()?.doubleValue(for: distanceUnit) ?? 0
                    self?.totalDistance = value

                default:
                    break
                }
            }
        }
    }
}
