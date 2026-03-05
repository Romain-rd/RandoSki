# 🏗️ Architecture - Gestion des Pauses Système

## 📐 Vue d'Ensemble

```
┌─────────────────────────────────────────────────────────────┐
│                    SOURCES DE PAUSE                         │
├─────────────────────────────────────────────────────────────┤
│  1. Bouton Action       → RandoSkiPauseWorkoutIntent        │
│  2. Appel Téléphonique  → watchOS (automatique)             │
│  3. Alarme/Timer        → watchOS (automatique)             │
│  4. UI Manuelle         → Button dans MainActivityView      │
│  5. Arrière-plan        → scenePhase .background            │
└─────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────┐
│              DÉTECTION CENTRALISÉE                          │
├─────────────────────────────────────────────────────────────┤
│  HKWorkoutSessionDelegate.didChangeTo(.paused)              │
│  → Appelé automatiquement par HealthKit                     │
│  → Détecte TOUTES les pauses (système + manuelles)         │
└─────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────┐
│              SOURCE DE VÉRITÉ UNIQUE                        │
├─────────────────────────────────────────────────────────────┤
│  HealthKitManager.isPaused: Bool                            │
│  → État synchronisé avec HKWorkoutSession                   │
└─────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────┐
│              RÉACTION AUTOMATIQUE                           │
├─────────────────────────────────────────────────────────────┤
│  MainActivityView.onChange(of: isPaused)                    │
│  → Pause/Reprise du GPS                                     │
│  → Calcul du temps de pause                                 │
│  → Mise à jour de l'UI                                      │
└─────────────────────────────────────────────────────────────┘
```

---

## 🔄 Flux de Données Détaillé

### Scénario 1 : Bouton Action (Pause)

```
┌──────────────┐
│ Utilisateur  │ Appuie sur bouton Action
│  (Digital    │
│   Crown)     │
└──────┬───────┘
       │
       ↓
┌────────────────────────────────────────────────────┐
│ watchOS                                            │
│ → Détecte l'appui sur le bouton Action            │
│ → Identifie que RandoSki a un workout actif       │
│ → Cherche l'intent associé                        │
└──────┬─────────────────────────────────────────────┘
       │
       ↓
┌────────────────────────────────────────────────────┐
│ RandoSkiPauseWorkoutIntent                         │
│ → perform() appelé automatiquement                 │
│ → await MainActor.run {                            │
│     HealthKitManager.shared.pauseWorkoutSession()  │
│     LocationManager.shared.pauseTracking()         │
│   }                                                │
└──────┬─────────────────────────────────────────────┘
       │
       ↓
┌────────────────────────────────────────────────────┐
│ HealthKitManager.pauseWorkoutSession()             │
│ → workoutSession?.pause()                          │
│ → HKWorkoutSession change d'état en .paused        │
└──────┬─────────────────────────────────────────────┘
       │
       ↓
┌────────────────────────────────────────────────────┐
│ HKWorkoutSessionDelegate                           │
│ → didChangeTo(.paused) appelé par HealthKit        │
│ → self.isPaused = true                             │
│ → print("⏸️ Session état: PAUSED")                │
└──────┬─────────────────────────────────────────────┘
       │
       ↓
┌────────────────────────────────────────────────────┐
│ MainActivityView                                   │
│ → .onChange(of: healthKitManager.isPaused)         │
│ → pauseStartTime = Date.now                        │
│ → locationManager.pauseTracking()                  │
│ → UI affiche "PAUSE" en orange                     │
└────────────────────────────────────────────────────┘
```

### Scénario 2 : Appel Téléphonique (Pause Automatique)

```
┌──────────────┐
│ Appel entrant│
│   sur Watch  │
└──────┬───────┘
       │
       ↓
┌────────────────────────────────────────────────────┐
│ watchOS                                            │
│ → Détecte appel entrant                            │
│ → Identifie workout actif (HKWorkoutSession)       │
│ → Met AUTOMATIQUEMENT en pause le workout          │
└──────┬─────────────────────────────────────────────┘
       │
       ↓
┌────────────────────────────────────────────────────┐
│ HKWorkoutSession                                   │
│ → État change automatiquement : .running → .paused │
│ → (watchOS gère cette transition)                  │
└──────┬─────────────────────────────────────────────┘
       │
       ↓
┌────────────────────────────────────────────────────┐
│ HKWorkoutSessionDelegate                           │
│ → didChangeTo(.paused, from: .running) appelé      │
│ → self.isPaused = true                             │
│ → print("🔄 Changement: running → paused")        │
└──────┬─────────────────────────────────────────────┘
       │
       ↓
┌────────────────────────────────────────────────────┐
│ MainActivityView                                   │
│ → .onChange(of: healthKitManager.isPaused)         │
│ → Réaction automatique (pause GPS, UI, etc.)      │
└────────────────────────────────────────────────────┘
```

### Scénario 3 : App en Arrière-Plan (PAS de Pause)

```
┌──────────────┐
│ Utilisateur  │ Appuie sur Digital Crown (quitte l'app)
│  (Digital    │
│   Crown)     │
└──────┬───────┘
       │
       ↓
┌────────────────────────────────────────────────────┐
│ watchOS                                            │
│ → L'app passe en arrière-plan                      │
│ → scenePhase change : .active → .background        │
└──────┬─────────────────────────────────────────────┘
       │
       ↓
┌────────────────────────────────────────────────────┐
│ RandoSkiApp                                        │
│ → .onChange(of: scenePhase)                        │
│ → handleScenePhaseChange(..., to: .background)     │
│ → print("🔵 App en ARRIÈRE-PLAN")                 │
│ → Workout CONTINUE (pas de pause)                  │
└──────┬─────────────────────────────────────────────┘
       │
       ↓
┌────────────────────────────────────────────────────┐
│ Background Execution                               │
│ → HKWorkoutSession reste en .running               │
│ → LocationManager continue (background updates)    │
│ → Timer continue de compter                        │
│ → GPS continue d'enregistrer                       │
└────────────────────────────────────────────────────┘
```

---

## 🔑 Composants Clés

### 1. HKWorkoutSessionDelegate

**Rôle :** Détecteur universel de tous les changements d'état

```swift
extension HealthKitManager: HKWorkoutSessionDelegate {
    func workoutSession(_ workoutSession: HKWorkoutSession, 
                       didChangeTo toState: HKWorkoutSessionState, 
                       from fromState: HKWorkoutSessionState, 
                       date: Date) {
        // Détecte TOUTES les transitions d'état
        // → Bouton Action
        // → Appel téléphonique
        // → Alarmes
        // → Pauses manuelles UI
    }
}
```

**Avantage :** Un seul point de détection pour toutes les sources de pause

### 2. Source de Vérité Unique

```swift
// Dans HealthKitManager
@Observable class HealthKitManager {
    var isPaused = false  // ← SOURCE DE VÉRITÉ
    
    // Mise à jour UNIQUEMENT par HKWorkoutSessionDelegate
}
```

```swift
// Dans MainActivityView
var isPaused: Bool {
    healthKitManager.isPaused  // ← Lecture seule
}
```

**Avantage :** Pas de désynchronisation possible

### 3. Réaction Automatique

```swift
// Dans MainActivityView
.onChange(of: healthKitManager.isPaused) { _, newValue in
    if newValue {
        // Pause détectée (quelle que soit la source)
        pauseStartTime = Date.now
        locationManager.pauseTracking()
    } else {
        // Reprise détectée
        totalPausedTime += Date.now.timeIntervalSince(pauseStartTime)
        locationManager.resumeTracking()
    }
}
```

**Avantage :** Code réactif, pas besoin de gérer manuellement chaque cas

---

## 🧩 Intégration avec watchOS

### Background Modes

```xml
<!-- Info.plist (ou Build Settings) -->
<key>UIBackgroundModes</key>
<array>
    <string>workout-processing</string>
</array>
```

**Permet :**
- ✅ Exécution en arrière-plan
- ✅ HKWorkoutSession reste active
- ✅ GPS continue en arrière-plan
- ✅ Intent Bouton Action fonctionnel

### Location Updates

```swift
// Dans LocationManager
locationManager.allowsBackgroundLocationUpdates = true
locationManager.activityType = .otherNavigation
```

**Permet :**
- ✅ GPS actif même app fermée
- ✅ Enregistrement continu du tracé
- ✅ Batterie optimisée

---

## 📊 Table de Décision

### Quand mettre en pause ?

| Événement | Action watchOS | Action RandoSki | Raison |
|-----------|---------------|-----------------|--------|
| Bouton Action | Intent appelé | ✅ Pause | Demande explicite utilisateur |
| Appel entrant | Auto-pause | ✅ Pause (détection auto) | Priorité système |
| Alarme/Timer | Auto-pause | ✅ Pause (détection auto) | Interruption système |
| App arrière-plan | Rien | ❌ Pas de pause | Workout continue |
| Pause UI manuelle | Rien | ✅ Pause | Demande explicite utilisateur |

### Quand NE PAS mettre en pause ?

| Événement | Action | Raison |
|-----------|--------|--------|
| App en arrière-plan | Continue | Utilisateur peut consulter autre chose |
| Notification affichée | Continue | Temporaire (scenePhase = .inactive) |
| Écran verrouillé | Continue | workout-processing actif |

---

## 🎯 Garanties de l'Architecture

### ✅ Cohérence

- **Une seule source de vérité** : `healthKitManager.isPaused`
- **Un seul point de mise à jour** : `HKWorkoutSessionDelegate`
- **Pas de race conditions** : Toutes les mises à jour via HealthKit

### ✅ Robustesse

- **Détection universelle** : Toutes les pauses sont capturées
- **Gestion d'erreurs** : `didFailWithError` gère les cas limites
- **Recovery** : `recoverOrEndStaleSession()` au démarrage

### ✅ Réactivité

- **UI synchronisée** : `.onChange(of: isPaused)` met à jour instantanément
- **GPS coordonné** : Pause/Reprise automatique
- **Timer précis** : Calcul du temps de pause exact

---

## 🔍 Debugging

### Logs à Surveiller

```
✅ Démarrage OK :
🚀 Tracking GPS démarré
🏔️ Session workout démarrée
✅ Collecte de données démarrée

✅ Pause OK :
🔄 Changement d'état workout: running → paused
⏸️ Session état: PAUSED
⏸️ Tracking GPS en pause

✅ Reprise OK :
🔄 Changement d'état workout: paused → running
▶️ Session état: RUNNING
▶️ Tracking GPS repris

✅ Arrière-plan OK :
📱 Transition: active → background
🔵 App en ARRIÈRE-PLAN
✅ Workout actif en arrière-plan
```

### Problèmes Potentiels

| Symptôme | Cause Probable | Solution |
|----------|----------------|----------|
| Bouton Action ne fonctionne pas | Background mode manquant | Ajouter `workout-processing` |
| Pause système non détectée | Delegate non assigné | Vérifier `session.delegate = self` |
| GPS s'arrête en arrière-plan | Background updates = false | Déjà corrigé dans code |
| UI ne se met pas à jour | @Observable manquant | Déjà implémenté |

---

## 📚 Fichiers Modifiés

1. **RandoSkiApp.swift** - Gestion `scenePhase`
2. **HealthKitManager.swift** - Delegate amélioré
3. **MainActivityView.swift** - Réaction `.onChange`
4. **StartWorkoutIntent.swift** - Intents Pause/Resume

## 📖 Documentation

1. **SYSTEM_PAUSE_HANDLING.md** - Vue d'ensemble
2. **PAUSE_ARCHITECTURE.md** - Ce fichier (architecture)
3. **PAUSE_SYSTEM_RESUME.md** - Guide implémentation
4. **PAUSE_CHECKLIST.md** - Tests et validation

---

**Architecture finalisée le 5 mars 2026** 🎿⛷️

```
                    🎿 RandoSki 🎿
         Gestion Automatique des Pauses Système
                   ✅ Production Ready
```
