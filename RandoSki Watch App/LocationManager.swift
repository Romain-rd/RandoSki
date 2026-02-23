//
//  LocationManager.swift
//  RandoSki Watch App
//
//  Created by Romain DEMOUSTIER on 15/02/2026.
//

import Foundation
import CoreLocation

/// LocationManager gère le tracking GPS avec protections contre les données aberrantes :
/// - Filtrage des positions imprécises (précision horizontale > 50m)
/// - Rejet des sauts de distance > 100m
/// - Validation de la précision verticale (< 20m pour les altitudes)
/// - Seuil de 2m pour le bruit GPS sur les dénivelés
/// - Filtrage des altitudes aberrantes (Δ > 50m ou taux > 2000 m/h)
/// - Lissage des vitesses de montée avec moyennes glissantes
/// - Rejet des vitesses extrêmes (< -1500 ou > 1500 m/h)
@Observable
class LocationManager: NSObject {
    static let shared = LocationManager()

    private let locationManager = CLLocationManager()
    
    // État de l'autorisation
    var authorizationStatus: CLAuthorizationStatus = .notDetermined
    var isAuthorized: Bool {
        authorizationStatus == .authorizedWhenInUse || authorizationStatus == .authorizedAlways
    }
    
    // Position actuelle
    var currentLocation: CLLocation?
    var latitude: Double = 0.0
    var longitude: Double = 0.0
    var altitude: Double = 0.0
    var speed: Double = 0.0 // m/s
    var course: Double = 0.0 // Direction (0-360°)
    var horizontalAccuracy: Double = 0.0
    var verticalAccuracy: Double = 0.0
    
    // Statistiques de parcours
    var totalDistance: Double = 0.0 // en mètres
    var totalElevationGain: Double = 0.0 // D+ en mètres
    var totalElevationLoss: Double = 0.0 // D- en mètres
    var maxAltitude: Double = 0.0
    var minAltitude: Double = 9999.0
    var maxSpeed: Double = 0.0 // m/s
    
    // Tracé GPS
    var locationPoints: [CLLocation] = []
    
    // Historique d'altitude pour calcul de vitesse de montée
    private var altitudeHistory: [(timestamp: Date, altitude: Double)] = []
    
    // État du GPS
    var isTracking = false
    var isGPSReady = false
    var isSearchingForSignal = false
    var gpsErrorMessage: String?
    
    // Mode adaptatif pour économie batterie
    private var isAdaptiveMode = true // Actif par défaut pour le ski de rando
    private var lastSpeedCheck = Date()
    
    // Position précédente pour calculs
    private var previousLocation: CLLocation?
    
    override init() {
        super.init()
        setupLocationManager()
        checkAuthorizationStatus()
    }
    
    // MARK: - Configuration
    
    private func setupLocationManager() {
        locationManager.delegate = self
        
        // Configuration optimisée pour SKI DE RANDONNÉE (longue durée)
        // Montée lente + descente rapide = besoin d'optimiser la batterie
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.distanceFilter = 10 // 10m = meilleur compromis rando (au lieu de 5m)
        locationManager.activityType = .otherNavigation // Meilleur pour rando que .fitness
        locationManager.allowsBackgroundLocationUpdates = true
        
        // Optimisations batterie supplémentaires
        if #available(watchOS 9.0, *) {
            locationManager.desiredAccuracy = kCLLocationAccuracyBest // Pas BestForNavigation (trop gourmand)
        }
        
        print("📍 LocationManager configuré pour SKI DE RANDONNÉE")
        print("📏 Distance filter: 10m - Précision: Best - Mode: OtherNavigation")
        print("🔋 Optimisé pour sorties longues (6-8h)")
    }
    
    // MARK: - Autorisation
    
    func requestAuthorization() {
        let status = locationManager.authorizationStatus
        
        switch status {
        case .notDetermined:
            locationManager.requestWhenInUseAuthorization()
            print("📍 Demande d'autorisation de localisation...")
            
        case .authorizedWhenInUse, .authorizedAlways:
            print("✅ Localisation autorisée")
            authorizationStatus = status
            
        case .denied, .restricted:
            print("❌ Localisation refusée ou restreinte")
            authorizationStatus = status
            
        @unknown default:
            print("⚠️ Statut de localisation inconnu")
            authorizationStatus = status
        }
    }
    
    private func checkAuthorizationStatus() {
        authorizationStatus = locationManager.authorizationStatus
    }
    
    // MARK: - Démarrage/Arrêt du tracking
    
    func startTracking() {
        guard isAuthorized else {
            print("⚠️ Localisation non autorisée")
            gpsErrorMessage = "Localisation non autorisée"
            return
        }
        
        guard !isTracking else {
            print("⚠️ Tracking déjà actif")
            return
        }
        
        // Réinitialiser les statistiques
        resetStats()
        
        // Indiquer que le GPS cherche un signal
        isSearchingForSignal = true
        isGPSReady = false
        gpsErrorMessage = nil
        
        // Démarrer les mises à jour
        locationManager.startUpdatingLocation()
        isTracking = true
        
        print("🚀 Tracking GPS démarré - Recherche de signal...")
    }
    
    func stopTracking() {
        guard isTracking else {
            print("⚠️ Tracking déjà arrêté")
            return
        }
        
        locationManager.stopUpdatingLocation()
        isTracking = false
        previousLocation = nil
        
        print("🛑 Tracking GPS arrêté")
        print("📊 Distance totale: \(String(format: "%.2f", totalDistance / 1000)) km")
        print("📊 D+: \(String(format: "%.0f", totalElevationGain)) m")
    }
    
    func pauseTracking() {
        guard isTracking else { return }
        
        locationManager.stopUpdatingLocation()
        print("⏸️ Tracking GPS en pause")
    }
    
    func resumeTracking() {
        guard isTracking else { return }
        
        locationManager.startUpdatingLocation()
        print("▶️ Tracking GPS repris")
    }
    
    // MARK: - Réinitialisation
    
    private func resetStats() {
        totalDistance = 0.0
        totalElevationGain = 0.0
        totalElevationLoss = 0.0
        maxAltitude = 0.0
        minAltitude = 9999.0
        maxSpeed = 0.0
        locationPoints.removeAll()
        altitudeHistory.removeAll()
        previousLocation = nil
        gpsErrorMessage = nil
        
        print("🔄 Statistiques GPS réinitialisées")
    }
    
    // MARK: - Traitement des positions
    
    private func processLocation(_ location: CLLocation) {
        // Ignorer les positions imprécises
        guard location.horizontalAccuracy > 0 && location.horizontalAccuracy < 50 else {
            print("⚠️ Position imprécise ignorée: \(location.horizontalAccuracy)m")
            return
        }
        
        // Mettre à jour la position actuelle
        currentLocation = location
        latitude = location.coordinate.latitude
        longitude = location.coordinate.longitude
        altitude = location.altitude
        speed = max(0, location.speed) // Ne pas afficher de vitesses négatives
        course = location.course
        horizontalAccuracy = location.horizontalAccuracy
        verticalAccuracy = location.verticalAccuracy
        
        // Ajouter au tracé
        locationPoints.append(location)
        
        // 🛡️ OPTION 1 : Filtrer les altitudes aberrantes avant de les ajouter à l'historique
        // Ne stocker que les altitudes précises et réalistes
        if location.verticalAccuracy > 0 && location.verticalAccuracy < 20 {
            // Vérifier que le changement d'altitude est réaliste
            var shouldAddToHistory = true
            
            if let lastAltitudeEntry = altitudeHistory.last {
                let altitudeChange = abs(location.altitude - lastAltitudeEntry.altitude)
                let timeElapsed = location.timestamp.timeIntervalSince(lastAltitudeEntry.timestamp)
                
                // Rejeter si le changement d'altitude est trop important (> 50m en une seule mesure)
                // ou si le taux de montée est irréaliste (> 2000 m/h = erreur GPS évidente)
                if altitudeChange > 50 {
                    print("⚠️ Altitude aberrante ignorée: Δ\(String(format: "%.0f", altitudeChange))m")
                    shouldAddToHistory = false
                } else if timeElapsed > 0 {
                    let ratePerHour = (altitudeChange / timeElapsed) * 3600
                    if ratePerHour > 2000 {
                        print("⚠️ Altitude aberrante ignorée: \(String(format: "%.0f", ratePerHour))m/h")
                        shouldAddToHistory = false
                    }
                }
            }
            
            if shouldAddToHistory {
                altitudeHistory.append((timestamp: location.timestamp, altitude: location.altitude))
            }
        }
        
        // Nettoyer l'historique des entrées trop anciennes (> 20 minutes)
        let twentyMinutesAgo = Date().addingTimeInterval(-20 * 60)
        altitudeHistory.removeAll { $0.timestamp < twentyMinutesAgo }
        
        // GPS prêt après la première position valide
        if !isGPSReady {
            isGPSReady = true
            isSearchingForSignal = false
            gpsErrorMessage = nil
            print("✅ GPS prêt - Position acquise")
        }
        
        // 🔋 MODE ADAPTATIF : Ajuster la précision selon la vitesse (économie batterie)
        if isAdaptiveMode {
            adjustGPSPrecisionBasedOnSpeed()
        }
        
        // Calculer la distance et le dénivelé
        if let previous = previousLocation {
            // Distance
            let distance = location.distance(from: previous)
            
            // Ignorer les sauts trop importants (erreurs GPS)
            if distance < 100 {
                totalDistance += distance
                
                // Dénivelé (seulement si précision verticale acceptable)
                if location.verticalAccuracy > 0 && location.verticalAccuracy < 20 {
                    let elevationChange = location.altitude - previous.altitude
                    
                    // Seuil de 2m pour éviter le bruit GPS
                    if elevationChange > 2 {
                        totalElevationGain += elevationChange
                    } else if elevationChange < -2 {
                        totalElevationLoss += abs(elevationChange)
                    }
                }
            }
        }
        
        // Mise à jour des extremums
        if altitude > maxAltitude {
            maxAltitude = altitude
        }
        if altitude < minAltitude && altitude > 0 {
            minAltitude = altitude
        }
        if speed > maxSpeed {
            maxSpeed = speed
        }
        
        // Sauvegarder pour le prochain calcul
        previousLocation = location
        
        // Log (optionnel, à retirer en production)
        #if DEBUG
        if locationPoints.count % 10 == 0 {
            print("📍 Position #\(locationPoints.count): \(String(format: "%.0f", altitude))m, " +
                  "D+: \(String(format: "%.0f", totalElevationGain))m, " +
                  "Distance: \(String(format: "%.2f", totalDistance / 1000))km")
        }
        #endif
    }
    
    // MARK: - Mode adaptatif pour économie batterie
    
    /// Ajuste la précision GPS selon la vitesse pour économiser la batterie
    /// - Montée lente (< 5 km/h) : Précision réduite (15m, économie max)
    /// - Vitesse modérée (5-15 km/h) : Précision moyenne (10m)
    /// - Descente rapide (> 15 km/h) : Précision maximale (5m)
    private func adjustGPSPrecisionBasedOnSpeed() {
        // Vérifier toutes les 30 secondes seulement (éviter ajustements trop fréquents)
        guard Date().timeIntervalSince(lastSpeedCheck) > 30 else { return }
        lastSpeedCheck = Date()
        
        let speedKmh = speed * 3.6
        let currentFilter = locationManager.distanceFilter
        
        // Déterminer le filtre optimal
        let optimalFilter: CLLocationDistance
        let reason: String
        
        if speedKmh < 5 {
            // MONTÉE LENTE - Économie maximale
            optimalFilter = 15
            reason = "montée lente"
        } else if speedKmh < 15 {
            // VITESSE MODÉRÉE - Équilibre
            optimalFilter = 10
            reason = "vitesse modérée"
        } else {
            // DESCENTE RAPIDE - Précision maximale
            optimalFilter = 5
            reason = "descente rapide"
        }
        
        // Appliquer le changement si nécessaire
        if currentFilter != optimalFilter {
            locationManager.distanceFilter = optimalFilter
            print("🔋 GPS adaptatif: \(optimalFilter)m (\(reason), \(String(format: "%.1f", speedKmh)) km/h)")
        }
    }
    
    /// Active/désactive le mode adaptatif
    func setAdaptiveMode(_ enabled: Bool) {
        isAdaptiveMode = enabled
        if !enabled {
            // Revenir à la config par défaut
            locationManager.distanceFilter = 10
            print("📍 Mode adaptatif désactivé - Filtre fixe: 10m")
        } else {
            print("🔋 Mode adaptatif activé - Ajustement automatique selon vitesse")
        }
    }
    
    // MARK: - Helpers
    
    /// Vitesse en km/h
    var speedKmh: Double {
        speed * 3.6
    }
    
    /// Distance en kilomètres
    var distanceKm: Double {
        totalDistance / 1000.0
    }
    
    /// Altitude formatée
    var altitudeFormatted: String {
        String(format: "%.0f", altitude)
    }
    
    /// Distance formatée
    var distanceFormatted: String {
        String(format: "%.2f", distanceKm)
    }
    
    /// D+ formaté
    var elevationGainFormatted: String {
        String(format: "%.0f", totalElevationGain)
    }
    
    /// Vitesse formatée
    var speedFormatted: String {
        String(format: "%.1f", speedKmh)
    }
    
    // MARK: - Vitesse de montée
    
    /// Calcule la vitesse de montée sur une période donnée (en m/h)
    /// - Parameter minutes: Nombre de minutes à considérer (ex: 5 ou 15)
    /// - Returns: Vitesse de montée en mètres par heure, ou nil si pas assez de données
    func climbingRate(overLastMinutes minutes: Int) -> Double? {
        guard !altitudeHistory.isEmpty else { return nil }
        
        // Vérifier qu'on a au moins la durée demandée (avec une tolérance de 90%)
        let requiredDuration = Double(minutes) * 60.0 * 0.9 // 90% de la durée demandée
        
        guard let oldestEntry = altitudeHistory.first else { return nil }
        
        let actualDuration = Date().timeIntervalSince(oldestEntry.timestamp)
        
        // Si on n'a pas assez d'historique, ne rien afficher
        guard actualDuration >= requiredDuration else {
            return nil
        }
        
        // 🛡️ OPTION 2 : Lisser les données avec une moyenne glissante
        // Au lieu de prendre un seul point, on prend une fenêtre de temps
        let targetDate = Date().addingTimeInterval(-Double(minutes) * 60)
        
        // Fenêtre de ±30 secondes autour de la date cible pour le lissage
        let windowStart = targetDate.addingTimeInterval(-30)
        let windowEnd = targetDate.addingTimeInterval(30)
        
        // Trouver toutes les entrées dans la fenêtre
        let entriesInWindow = altitudeHistory.filter { entry in
            entry.timestamp >= windowStart && entry.timestamp <= windowEnd
        }
        
        // Si on a des données dans la fenêtre, calculer la moyenne
        let oldAltitude: Double
        let oldTimestamp: Date
        
        if !entriesInWindow.isEmpty {
            // Moyenne lissée
            oldAltitude = entriesInWindow.map { $0.altitude }.reduce(0, +) / Double(entriesInWindow.count)
            // Timestamp médian
            oldTimestamp = entriesInWindow[entriesInWindow.count / 2].timestamp
        } else {
            // Sinon, chercher l'entrée la plus proche
            guard let closestEntry = altitudeHistory.min(by: { entry1, entry2 in
                abs(entry1.timestamp.timeIntervalSince(targetDate)) < abs(entry2.timestamp.timeIntervalSince(targetDate))
            }) else {
                return nil
            }
            oldAltitude = closestEntry.altitude
            oldTimestamp = closestEntry.timestamp
        }
        
        // Altitude actuelle (lissée aussi si possible avec les 3 dernières valeurs)
        let currentAltitude: Double
        if altitudeHistory.count >= 3 {
            // Moyenne des 3 dernières altitudes pour lisser le bruit
            let lastThree = altitudeHistory.suffix(3)
            currentAltitude = lastThree.map { $0.altitude }.reduce(0, +) / Double(lastThree.count)
        } else {
            currentAltitude = altitude
        }
        
        // Différence d'altitude
        let altitudeDiff = currentAltitude - oldAltitude
        
        // Temps écoulé réel (en heures)
        let timeElapsed = Date().timeIntervalSince(oldTimestamp) / 3600.0
        
        guard timeElapsed > 0 else { return nil }
        
        // Vitesse de montée en m/h
        let rate = altitudeDiff / timeElapsed
        
        // 🛡️ OPTION 2 : Rejeter les valeurs extrêmes aberrantes
        // Pour le ski de rando : -1500 m/h (descente rapide) à +1500 m/h (impossible en montée)
        guard rate > -1500 && rate < 1500 else {
            print("⚠️ Vitesse de montée aberrante rejetée: \(String(format: "%.0f", rate)) m/h")
            return nil
        }
        
        return rate
    }
}

// MARK: - CLLocationManagerDelegate

extension LocationManager: CLLocationManagerDelegate {
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        processLocation(location)
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        if let clError = error as? CLError {
            switch clError.code {
            case .denied:
                print("❌ Accès à la localisation refusé")
                authorizationStatus = .denied
                gpsErrorMessage = "Accès refusé"
                isSearchingForSignal = false
                
            case .locationUnknown:
                print("⚠️ Position inconnue temporairement - Le GPS cherche un signal...")
                gpsErrorMessage = "Recherche de signal GPS..."
                isSearchingForSignal = true
                // NE PAS arrêter le tracking, c'est temporaire !
                
            case .network:
                print("❌ Erreur réseau GPS")
                gpsErrorMessage = "Erreur réseau"
                
            default:
                print("❌ Erreur CoreLocation: \(clError.code.rawValue)")
                gpsErrorMessage = "Erreur GPS (\(clError.code.rawValue))"
            }
        } else {
            print("❌ Erreur GPS: \(error.localizedDescription)")
            gpsErrorMessage = error.localizedDescription
        }
    }
    
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        authorizationStatus = status
        
        switch status {
        case .notDetermined:
            print("📍 Autorisation non déterminée")
            
        case .restricted:
            print("❌ Localisation restreinte")
            
        case .denied:
            print("❌ Localisation refusée")
            
        case .authorizedAlways:
            print("✅ Localisation autorisée (toujours)")
            
        case .authorizedWhenInUse:
            print("✅ Localisation autorisée (en utilisation)")
            
        @unknown default:
            print("⚠️ Statut d'autorisation inconnu")
        }
    }
}
