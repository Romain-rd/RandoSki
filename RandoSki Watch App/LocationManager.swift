//
//  LocationManager.swift
//  RandoSki Watch App
//
//  Created by Romain DEMOUSTIER on 15/02/2026.
//

import Foundation
import CoreLocation

@Observable
class LocationManager: NSObject {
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
