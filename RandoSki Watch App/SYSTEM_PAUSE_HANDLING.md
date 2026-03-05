# 🔔 Gestion des Pauses Système - RandoSki

## 📱 Scénarios de Pause sur watchOS

### 1. **Bouton Action (Digital Crown)**
- **Déclencheur** : Appui sur le bouton Action pendant un workout
- **Comportement** : Intent `PauseWorkoutIntent` appelé automatiquement
- **Gestion** : Via `RandoSkiPauseWorkoutIntent` dans `StartWorkoutIntent.swift`
- **✅ Déjà implémenté**

### 2. **Téléphone Entrant**
- **Déclencheur** : Appel téléphonique reçu sur l'Apple Watch
- **Comportement** : watchOS met automatiquement en pause les workouts actifs
- **Gestion** : Via `HKWorkoutSessionDelegate` → `didChangeTo .paused`
- **✅ Géré automatiquement par HealthKit**

### 3. **Batterie Faible**
- **Déclencheur** : watchOS active le mode économie d'énergie
- **Comportement** : Peut demander de mettre en pause ou terminer le workout
- **Gestion** : Via notifications système
- **⚠️ À implémenter** (optionnel)

### 4. **App en Arrière-Plan**
- **Déclencheur** : Utilisateur appuie sur Digital Crown pour sortir de l'app
- **Comportement** : L'app continue en arrière-plan (background mode actif)
- **Gestion** : Via `scenePhase` → `.background`
- **✅ Implémenté dans RandoSkiApp.swift**

### 5. **Alarme ou Timer**
- **Déclencheur** : Alarme système ou timer
- **Comportement** : watchOS peut interrompre temporairement
- **Gestion** : Via `HKWorkoutSessionDelegate`
- **✅ Géré automatiquement par HealthKit**

---

## 🛡️ Architecture de Gestion des Pauses

### Source de Vérité Unique
```swift
// MainActivityView.swift
var isPaused: Bool {
    healthKitManager.isPaused  // ← État de HKWorkoutSession
}
```

### Flux de Pause

1. **Demande de pause** (depuis n'importe où)
   - Bouton Action → `RandoSkiPauseWorkoutIntent.perform()`
   - UI manuelle → `healthKitManager.pauseWorkoutSession()`
   - Système → `HKWorkoutSession.pause()` automatique

2. **Notification du changement**
   ```swift
   // HKWorkoutSessionDelegate
   func workoutSession(_ workoutSession: HKWorkoutSession, 
                      didChangeTo toState: HKWorkoutSessionState, 
                      from fromState: HKWorkoutSessionState, 
                      date: Date)
   ```

3. **Mise à jour de l'état**
   ```swift
   // HealthKitManager.swift
   self.isPaused = (toState == .paused)
   ```

4. **Réaction dans l'UI**
   ```swift
   // MainActivityView.swift
   .onChange(of: healthKitManager.isPaused) { _, newValue in
       if newValue {
           pauseStartTime = Date.now
           locationManager.pauseTracking()
       } else {
           // Reprise...
       }
   }
   ```

---

## 🔧 Implémentation

### ✅ Déjà en Place

#### 1. RandoSkiApp.swift
```swift
@Environment(\.scenePhase) private var scenePhase

.onChange(of: scenePhase) { oldPhase, newPhase in
    // Gestion du cycle de vie de l'app
    // Le workout continue en arrière-plan
}
```

#### 2. HealthKitManager.swift
```swift
extension HealthKitManager: HKWorkoutSessionDelegate {
    func workoutSession(..., didChangeTo toState: ...) {
        switch toState {
        case .paused:
            self.isPaused = true  // ← Détecte toutes les pauses
        case .running:
            self.isPaused = false
        // ...
        }
    }
}
```

#### 3. MainActivityView.swift
```swift
.onChange(of: healthKitManager.isPaused) { _, newValue in
    if newValue {
        locationManager.pauseTracking()  // ← Pause GPS
        pauseStartTime = Date.now
    } else {
        locationManager.resumeTracking()  // ← Reprise GPS
        totalPausedTime += Date.now.timeIntervalSince(pauseStartTime)
    }
}
```

#### 4. StartWorkoutIntent.swift
```swift
struct RandoSkiPauseWorkoutIntent: PauseWorkoutIntent {
    func perform() async throws -> some IntentResult {
        await MainActor.run {
            HealthKitManager.shared.pauseWorkoutSession()
            LocationManager.shared.pauseTracking()
        }
        return .result(actionButtonIntent: RandoSkiResumeWorkoutIntent())
    }
}
```

---

## 📊 Tableau Récapitulatif

| Scénario | Déclencheur | Détection | Action | Status |
|----------|------------|-----------|--------|--------|
| Bouton Action | Intent système | `PauseWorkoutIntent` | Pause workout + GPS | ✅ |
| Appel entrant | watchOS | `HKWorkoutSessionDelegate` | Auto-pause | ✅ |
| App en arrière-plan | Digital Crown | `scenePhase` | Continue en background | ✅ |
| Batterie faible | watchOS | Notifications | À implémenter | ⚠️ |
| Alarme/Timer | watchOS | `HKWorkoutSessionDelegate` | Auto-pause | ✅ |

---

## 🚀 Améliorations Possibles

### 1. Notifications Batterie (Optionnel)
```swift
// Dans RandoSkiApp.swift
import Combine

@State private var batteryMonitor: AnyCancellable?

init() {
    batteryMonitor = WKInterfaceDevice.current()
        .publisher(for: \.batteryLevel)
        .sink { level in
            if level < 0.1 { // < 10%
                // Afficher alerte pour terminer le workout
            }
        }
}
```

### 2. Auto-Save lors de la mise en arrière-plan
```swift
case .background:
    // Sauvegarder l'état actuel
    Task {
        await saveWorkoutProgress()
    }
```

### 3. Détection de Crash/Force Quit
```swift
// Dans HealthKitManager.init()
Task {
    await recoverOrEndStaleSession()  // ← Déjà implémenté ✅
}
```

---

## 🎯 Résultat

**Toutes les pauses système sont gérées automatiquement !**

- ✅ Bouton Action → Intent `PauseWorkoutIntent`
- ✅ Appel téléphonique → `HKWorkoutSessionDelegate`
- ✅ App en arrière-plan → Continue avec background modes
- ✅ Source de vérité unique → `healthKitManager.isPaused`
- ✅ UI réactive → `.onChange(of: isPaused)`

**Aucune action manuelle nécessaire de la part de l'utilisateur** 🎉

---

## 🧪 Tests

### Test 1 : Bouton Action
1. Démarrer un workout
2. Appuyer sur le bouton Action
3. ✅ Le workout doit se mettre en pause
4. ✅ Le GPS doit s'arrêter
5. ✅ Le timer doit se figer

### Test 2 : Appel Entrant
1. Démarrer un workout
2. Recevoir un appel téléphonique
3. ✅ watchOS met automatiquement en pause
4. ✅ L'app détecte via `HKWorkoutSessionDelegate`

### Test 3 : App en Arrière-Plan
1. Démarrer un workout
2. Appuyer sur Digital Crown
3. ✅ L'app continue en arrière-plan
4. ✅ Le workout n'est PAS en pause
5. ✅ Le GPS continue d'enregistrer

---

**Documentation mise à jour le 5 mars 2026** 🎿
