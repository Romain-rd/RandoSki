# 📍 Configuration CoreLocation pour RandoSki

## ⚙️ Permissions Required dans Info.plist

Ajoutez ces clés dans le fichier `Info.plist` de votre **Watch App** :

### Pour watchOS

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>RandoSki a besoin de votre position pour enregistrer votre parcours, l'altitude et le dénivelé pendant vos sorties de ski de randonnée.</string>

<key>NSLocationAlwaysAndWhenInUseUsageDescription</key>
<string>RandoSki enregistre votre position même en arrière-plan pour capturer l'intégralité de votre parcours.</string>

<key>UIBackgroundModes</key>
<array>
    <string>location</string>
</array>
```

## 📝 Instructions

### 1. Ouvrir le fichier Info.plist

Dans Xcode :
1. Sélectionnez le target **RandoSki Watch App**
2. Allez dans l'onglet **Info**
3. Ou ouvrez directement `RandoSki Watch App/Info.plist`

### 2. Ajouter les clés

**Option A - Via l'éditeur visuel (recommandé) :**

1. Cliquez sur le bouton `+` dans la liste
2. Ajoutez `Privacy - Location When In Use Usage Description`
3. Valeur : `RandoSki a besoin de votre position pour enregistrer votre parcours, l'altitude et le dénivelé pendant vos sorties de ski de randonnée.`

4. Cliquez sur le bouton `+` à nouveau
5. Ajoutez `Privacy - Location Always and When In Use Usage Description`
6. Valeur : `RandoSki enregistre votre position même en arrière-plan pour capturer l'intégralité de votre parcours.`

7. Cliquez sur le bouton `+` à nouveau
8. Ajoutez `Required background modes`
9. Cliquez sur la flèche pour développer
10. Ajoutez un item : `App registers for location updates`

**Option B - Via l'éditeur de code source :**

1. Clic droit sur `Info.plist` > **Open As** > **Source Code**
2. Copiez-collez le XML ci-dessus entre les balises `<dict>` et `</dict>`

## 🎯 Utilisation du LocationManager

### 1. Créer une instance

```swift
// Dans ContentView.swift
@State private var locationManager = LocationManager()
```

### 2. Demander l'autorisation

```swift
// Au lancement de l'app
.onAppear {
    locationManager.requestAuthorization()
}
```

### 3. Démarrer le tracking

```swift
// Quand l'activité démarre
locationManager.startTracking()
```

### 4. Accéder aux données

```swift
// Altitude actuelle
Text("\(Int(locationManager.altitude)) m")

// Dénivelé positif
Text("+\(Int(locationManager.totalElevationGain))m")

// Distance
Text(String(format: "%.2f km", locationManager.distanceKm))

// Vitesse
Text(String(format: "%.1f km/h", locationManager.speedKmh))
```

### 5. Arrêter le tracking

```swift
// À la fin de l'activité
locationManager.stopTracking()
```

## 📊 Données Disponibles

### Position Actuelle
- `latitude: Double` - Latitude en degrés
- `longitude: Double` - Longitude en degrés
- `altitude: Double` - Altitude en mètres
- `speed: Double` - Vitesse en m/s
- `course: Double` - Direction (0-360°)
- `horizontalAccuracy: Double` - Précision horizontale
- `verticalAccuracy: Double` - Précision verticale

### Statistiques de Parcours
- `totalDistance: Double` - Distance totale en mètres
- `totalElevationGain: Double` - Dénivelé positif (D+)
- `totalElevationLoss: Double` - Dénivelé négatif (D-)
- `maxAltitude: Double` - Altitude maximale
- `minAltitude: Double` - Altitude minimale
- `maxSpeed: Double` - Vitesse maximale

### Tracé GPS
- `locationPoints: [CLLocation]` - Tous les points GPS enregistrés
- `currentLocation: CLLocation?` - Position actuelle

### État
- `isAuthorized: Bool` - Autorisation accordée ?
- `isTracking: Bool` - Tracking actif ?
- `isGPSReady: Bool` - GPS prêt (position acquise) ?

## 🎨 Helpers Formatés

```swift
locationManager.altitudeFormatted      // "1247"
locationManager.distanceFormatted      // "8.73"
locationManager.elevationGainFormatted // "312"
locationManager.speedFormatted         // "4.2"
```

## 🔧 Fonctionnalités Avancées

### Pause/Reprise

```swift
// Mettre en pause (économie batterie)
locationManager.pauseTracking()

// Reprendre
locationManager.resumeTracking()
```

### Précision du GPS

Le LocationManager filtre automatiquement :
- ✅ Précision horizontale < 50m
- ✅ Précision verticale < 20m pour le dénivelé
- ✅ Seuil de 2m pour éviter le bruit GPS sur le dénivelé
- ✅ Ignore les sauts > 100m (erreurs GPS)
- ✅ Mise à jour tous les 5 mètres minimum

### Configuration

```swift
// Dans LocationManager.swift
locationManager.desiredAccuracy = kCLLocationAccuracyBest
locationManager.distanceFilter = 5 // Mise à jour tous les 5m
locationManager.activityType = .fitness
locationManager.allowsBackgroundLocationUpdates = true
```

## 🧪 Test

### Sur Simulateur
Le simulateur peut simuler un parcours :
1. **Debug** > **Simulate Location**
2. Choisir un lieu ou créer un parcours GPX

### Sur Appareil Réel
⚠️ Nécessaire pour des données précises !
- GPS réel
- Altitude barométrique (Apple Watch Series 3+)
- Suivi en arrière-plan

## 🔐 Confidentialité

- ✅ Position utilisée uniquement localement
- ✅ Aucune transmission à des serveurs
- ✅ Données stockées uniquement dans HealthKit
- ✅ Contrôle utilisateur total

## ⚡ Optimisation Batterie

Le LocationManager est optimisé pour :
- Mise à jour tous les 5m (pas à chaque seconde)
- Filtre de précision (ignore les positions imprécises)
- Type d'activité `.fitness`
- Possibilité de pause/reprise

## 📱 Compatibilité

- ✅ watchOS 10.0+
- ✅ Apple Watch Series 4 et ultérieures (GPS intégré)
- ✅ Apple Watch SE (GPS ou GPS + Cellular)
- ✅ Apple Watch Ultra (GPS dual-frequency)

---

**LocationManager configuré et prêt ! 📍✅**
