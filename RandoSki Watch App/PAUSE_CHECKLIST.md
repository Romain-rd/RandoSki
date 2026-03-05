# ✅ Checklist - Gestion des Pauses Système

## 🎯 Vérifications Finales

### 1. Configuration du Projet ✅

- [x] **Background Modes activés**
  - Target : `RandoSki Watch App`
  - Capabilities : Background Modes → `workout-processing`
  
- [x] **LocationManager configuré pour arrière-plan**
  ```swift
  locationManager.allowsBackgroundLocationUpdates = true
  ```

### 2. Code Implémenté ✅

- [x] **RandoSkiApp.swift** - Gestion `scenePhase`
- [x] **HealthKitManager.swift** - `HKWorkoutSessionDelegate` amélioré
- [x] **MainActivityView.swift** - Réaction `.onChange(of: isPaused)`
- [x] **StartWorkoutIntent.swift** - `PauseWorkoutIntent` / `ResumeWorkoutIntent`

### 3. Tests Requis 🧪

#### Test Simulateur (Limité)
- [ ] Démarrer un workout
- [ ] Cliquer sur Digital Crown (arrière-plan)
- [ ] Vérifier logs : `🔵 App en ARRIÈRE-PLAN`
- [ ] Revenir dans l'app
- [ ] Vérifier logs : `🟢 App ACTIVE`

#### Test Appareil Réel (Complet)
- [ ] **Bouton Action**
  - Démarrer workout
  - Appuyer sur bouton Action
  - Vérifier : UI affiche "PAUSE" en orange
  - Appuyer à nouveau
  - Vérifier : UI affiche "ACTIF" en vert

- [ ] **Appel Téléphonique**
  - Démarrer workout
  - Recevoir un appel
  - Vérifier : Pause automatique
  - Terminer l'appel
  - Appuyer sur "Reprendre"
  - Vérifier : GPS reprend

- [ ] **Arrière-Plan**
  - Démarrer workout
  - Sortir de l'app (Digital Crown)
  - Attendre 30 secondes
  - Revenir dans l'app
  - Vérifier : Timer a continué
  - Vérifier : Distance a augmenté

### 4. Logs à Surveiller 📊

#### Démarrage Normal
```
🚀 Tracking GPS démarré - Recherche de signal...
🏔️ Session workout démarrée - Sports de neige
✅ Collecte de données démarrée
```

#### Pause Système
```
🔄 Changement d'état workout: running → paused
⏸️ Session état: PAUSED (pause système ou manuelle)
⏸️ Tracking GPS en pause
```

#### Reprise
```
🔄 Changement d'état workout: paused → running
▶️ Session état: RUNNING (workout actif)
▶️ Tracking GPS repris
```

#### Arrière-Plan
```
📱 Transition: active → background
🔵 App en ARRIÈRE-PLAN - Workout continue
✅ Workout actif en arrière-plan - GPS continue
📍 Background location: true
```

### 5. Comportements Attendus ✅

| Situation | Workout | GPS | Timer | UI |
|-----------|---------|-----|-------|-----|
| Démarrage | ▶️ Actif | ▶️ Actif | ⏱️ Compte | "ACTIF" vert |
| Bouton Action (pause) | ⏸️ Pause | ⏸️ Pause | ⏸️ Figé | "PAUSE" orange |
| Bouton Action (reprise) | ▶️ Actif | ▶️ Actif | ⏱️ Compte | "ACTIF" vert |
| Appel entrant | ⏸️ Pause auto | ⏸️ Pause | ⏸️ Figé | "PAUSE" orange |
| Arrière-plan | ▶️ Actif | ▶️ Actif | ⏱️ Compte | (masqué) |

### 6. Erreurs Potentielles ⚠️

#### Si le bouton Action ne fonctionne pas :
```
Cause : Background mode non activé
Solution : Xcode → Target → Signing & Capabilities → + Background Modes → workout-processing
```

#### Si l'app se met en pause en arrière-plan :
```
Cause : allowsBackgroundLocationUpdates = false
Solution : Déjà corrigé dans LocationManager.swift (ligne 125)
```

#### Si la pause système n'est pas détectée :
```
Cause : HKWorkoutSessionDelegate non appelé
Solution : Vérifier que session.delegate = self (ligne 163 HealthKitManager.swift)
```

### 7. Documentation Créée 📚

- [x] `SYSTEM_PAUSE_HANDLING.md` - Architecture complète
- [x] `PAUSE_SYSTEM_RESUME.md` - Récapitulatif implémentation
- [x] `PAUSE_CHECKLIST.md` - Ce fichier

---

## 🎯 Validation Finale

### ✅ Tout fonctionne si :

1. Le bouton Action met en pause/reprend le workout
2. Un appel entrant met automatiquement en pause
3. L'app continue en arrière-plan sans se mettre en pause
4. L'UI affiche correctement "PAUSE" / "ACTIF"
5. Le GPS s'arrête en pause et reprend ensuite
6. Le timer se fige en pause

### 🚀 Prêt pour Production

Quand tous les tests sont ✅, l'app est prête à gérer toutes les pauses système automatiquement !

---

**Checklist créée le 5 mars 2026** 🎿
