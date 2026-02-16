# 🚀 Guide de Migration vers Version 2

## 📦 Qu'est-ce que la Version 2 ?

La **Version 2** intègre le `WorkoutManager` pour une gestion complète de la session d'entraînement avec :
- ✅ Calcul automatique des statistiques cumulatives
- ✅ FC min/max/moyenne
- ✅ Estimation des calories en temps réel
- ✅ Gestion pause/reprise propre
- ✅ Zones de fréquence cardiaque intégrées
- ✅ 4 pages swipables au lieu de 3

---

## 🔄 Migration en 5 Minutes

### Étape 1 : Renommer les fichiers

**Terminal :**
```bash
cd /chemin/vers/votre/projet/RandoSki\ Watch\ App

# Renommer l'ancienne version
mv MainActivityView.swift MainActivityViewV1.swift

# Renommer la nouvelle version
mv MainActivityViewV2.swift MainActivityView.swift
```

**Ou dans Xcode :**
1. Clic droit sur `MainActivityView.swift` → Rename → `MainActivityViewV1.swift`
2. Clic droit sur `MainActivityViewV2.swift` → Rename → `MainActivityView.swift`

### Étape 2 : Mettre à jour ContentView

Ouvrir `ContentView.swift` et remplacer :

**Avant :**
```swift
struct ContentView: View {
    @State private var workoutState: WorkoutState = .preActivity
    @State private var healthKitManager = HealthKitManager()
    
    var body: some View {
        Group {
            switch workoutState {
            case .active:
                MainActivityView()
                    .toolbar { ... }
            ...
            }
        }
    }
}
```

**Après :**
```swift
struct ContentView: View {
    @State private var workoutState: WorkoutState = .preActivity
    @State private var healthKitManager = HealthKitManager()
    @State private var workoutManager: WorkoutManager?
    
    var body: some View {
        Group {
            switch workoutState {
            case .preActivity:
                PreActivityView(healthKitManager: healthKitManager) {
                    // Créer le WorkoutManager au démarrage
                    workoutManager = WorkoutManager(healthKitManager: healthKitManager)
                    workoutManager?.startWorkout()
                    workoutState = .active
                }
                
            case .active:
                if let manager = workoutManager {
                    MainActivityView(workoutManager: manager)
                        .toolbar {
                            ToolbarItem(placement: .topBarTrailing) {
                                Button {
                                    manager.pauseWorkout()
                                    workoutState = .paused
                                } label: {
                                    Image(systemName: "pause.circle.fill")
                                        .foregroundStyle(.orange)
                                }
                            }
                        }
                }
                
            case .paused:
                if let manager = workoutManager {
                    PauseView {
                        manager.resumeWorkout()
                        workoutState = .active
                    } onEnd: {
                        Task {
                            try? await manager.endWorkout()
                            workoutState = .summary
                        }
                    }
                }
                
            case .summary:
                SummaryView {
                    workoutManager = nil
                    workoutState = .preActivity
                }
            }
        }
        .onAppear {
            Task {
                await healthKitManager.requestAuthorization()
            }
        }
    }
}
```

### Étape 3 : Mettre à jour PauseView pour afficher les vraies stats

Ouvrir `PauseView.swift` et ajouter un paramètre optionnel :

**Avant :**
```swift
struct PauseView: View {
    let duration: TimeInterval = 2538
    let distance: Double = 4.2
    let elevationGain: Int = 687
    let averageHeartRate: Int = 138
    ...
}
```

**Après :**
```swift
struct PauseView: View {
    let workoutManager: WorkoutManager?
    var onResume: () -> Void
    var onEnd: () -> Void
    
    var duration: TimeInterval {
        workoutManager?.totalDuration ?? 0
    }
    
    var distance: Double {
        workoutManager?.totalDistance ?? 0
    }
    
    var elevationGain: Int {
        Int(workoutManager?.totalElevationGain ?? 0)
    }
    
    var averageHeartRate: Int {
        workoutManager?.averageHeartRate ?? 0
    }
    
    var body: some View {
        // Reste identique
        ...
    }
}
```

### Étape 4 : Mettre à jour SummaryView pour afficher les vraies stats

Même chose pour `SummaryView.swift` :

```swift
struct SummaryView: View {
    let workoutManager: WorkoutManager?
    var onDone: () -> Void
    
    var duration: TimeInterval {
        workoutManager?.totalDuration ?? 5025
    }
    
    var distance: Double {
        workoutManager?.totalDistance ?? 8.7
    }
    
    var maxAltitude: Int {
        Int(workoutManager?.maxAltitude ?? 2847)
    }
    
    // ... etc pour toutes les stats
    
    var body: some View {
        // Reste identique
        ...
    }
}
```

---

## ✅ Vérification

Après migration, vous devriez avoir :

### Fichiers
```
✓ MainActivityView.swift        (anciennement V2)
✓ MainActivityViewV1.swift      (backup de l'ancienne version)
✓ ContentView.swift             (mis à jour)
✓ PauseView.swift               (mis à jour)
✓ SummaryView.swift             (mis à jour)
```

### Fonctionnalités
```
✓ FC réelle affichée
✓ Zone FC visible sous le cœur
✓ 4 pages swipables :
  1. Stats principales
  2. Zones FC colorées
  3. Stats détaillées
  4. Carte
✓ Stats réelles dans PauseView
✓ Stats réelles dans SummaryView
✓ Calories calculées automatiquement
✓ FC min/max/moy trackées
```

---

## 🆕 Nouvelles Fonctionnalités V2

### Page Zones de Fréquence Cardiaque
```
Swipe vers la gauche depuis l'écran principal
→ Vue avec 5 zones colorées
→ Indicateur de zone actuelle
→ Barre de progression
→ Détails de chaque zone
```

### Stats Améliorées
```
Page 3 (Stats détaillées) affiche maintenant :
• Distance réelle (si CoreLocation ajouté)
• FC moy/min/max depuis le début
• Alt min/max
• Calories estimées en temps réel
```

### Calcul Automatique des Calories
```
Basé sur :
• Dénivelé cumulé (0.5 kcal/m)
• Durée de l'activité (5 kcal/min)
• Mis à jour chaque seconde
```

---

## 🔧 Configuration Additionnelle (Optionnelle)

### Personnaliser la FC Max

Dans `HeartRateZone.zone()`, vous pouvez ajuster :

```swift
// Par défaut : 190 bpm
static func zone(for heartRate: Int, maxHeartRate: Int = 190)

// Pour calculer automatiquement : 220 - âge
let age = 30 // À récupérer du profil utilisateur
let maxHR = 220 - age
HeartRateZone.zone(for: heartRate, maxHeartRate: maxHR)
```

### Activer la Sauvegarde Automatique

À la fin d'une session, le workout est automatiquement sauvegardé dans HealthKit avec :
- Date et heure de début/fin
- Durée totale
- Distance parcourue
- Dénivelé cumulé
- Calories brûlées

---

## 🐛 Dépannage

### Problème : "Cannot find 'workoutManager' in scope"

**Solution :** Vérifiez que vous avez bien mis à jour `ContentView.swift` avec :
```swift
@State private var workoutManager: WorkoutManager?
```

### Problème : Stats restent à 0 dans PauseView

**Solution :** Assurez-vous de passer `workoutManager` à `PauseView` :
```swift
PauseView(workoutManager: manager) { ... }
```

### Problème : App crash au démarrage

**Solution :** Vérifiez que `MainActivityView` reçoit bien le `workoutManager` :
```swift
if let manager = workoutManager {
    MainActivityView(workoutManager: manager)
}
```

---

## 📊 Comparaison V1 vs V2

| Fonctionnalité | V1 | V2 |
|----------------|----|----|
| FC réelle | ✅ | ✅ |
| Zones FC | ❌ | ✅ |
| Stats cumulatives | ❌ | ✅ |
| Calories estimées | ❌ | ✅ |
| FC min/max/moy | ❌ | ✅ |
| Sauvegarde HealthKit | ❌ | ✅ |
| Pages swipables | 3 | 4 |
| WorkoutManager | ❌ | ✅ |

---

## 🎯 Après la Migration

### Prochaine Étape : CoreLocation

Maintenant que vous avez la V2, l'étape suivante naturelle est d'ajouter CoreLocation pour :
- Altitude GPS réelle
- Calcul automatique du dénivelé
- Suivi du parcours
- Distance réelle
- Vitesse en temps réel

Voir le guide `CORELOCATION_INTEGRATION.md` (à créer).

---

## 💾 Rollback (Retour Arrière)

Si vous voulez revenir à la V1 :

```bash
# Sauvegarder la V2
mv MainActivityView.swift MainActivityViewV2_backup.swift

# Restaurer la V1
mv MainActivityViewV1.swift MainActivityView.swift

# Restaurer ContentView (avoir un backup !)
git checkout ContentView.swift
# ou restaurer depuis votre backup
```

---

## 📚 Documentation

Pour plus d'informations sur WorkoutManager :
- `WorkoutManager.swift` - Code source avec commentaires
- `README.md` - Section "WorkoutManager"
- `PROJECT_STRUCTURE.md` - Architecture

---

**Bonne migration ! 🚀**

*La Version 2 vous donne une base solide pour ajouter CoreLocation, SwiftData, et plus encore.*
