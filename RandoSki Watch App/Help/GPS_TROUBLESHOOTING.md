# 🛰️ Guide de résolution des problèmes GPS

## ❌ Erreur: `kCLErrorDomain error 0` (CLError.locationUnknown)

Cette erreur signifie que **le GPS cherche encore un signal**. C'est normal au démarrage !

---

## 🔍 Diagnostic rapide

### 1. Vérifier les autorisations

✅ **Info.plist configuré** avec les clés :
- `NSLocationWhenInUseUsageDescription`
- `NSLocationAlwaysAndWhenInUseUsageDescription`
- `UIBackgroundModes` (location, workout-processing)

✅ **Autorisation demandée** via `requestWhenInUseAuthorization()`

### 2. Conditions nécessaires pour le GPS

Sur **Apple Watch** :

#### Modèles GPS seul (SE, Series 6, 7, 8, 9, 10 GPS)
- ⚠️ **iPhone requis à proximité** (Bluetooth activé)
- Le GPS de l'iPhone est utilisé
- Distance max ~10m de l'iPhone

#### Modèles GPS + Cellular
- ✅ GPS intégré dans la montre
- Fonctionne sans iPhone
- Meilleure réception

### 3. Environnement

Le GPS fonctionne **uniquement à l'extérieur** :

❌ **Ne fonctionne PAS** :
- À l'intérieur (maison, bureau)
- Dans un bâtiment
- Sous un toit
- Dans une voiture (pare-brise teinté)

✅ **Fonctionne** :
- À l'extérieur, ciel dégagé
- En randonnée, ski
- En course à pied dehors

---

## ⏱️ Temps d'acquisition du signal

Le GPS peut prendre du temps au démarrage :

| Situation | Temps moyen |
|-----------|-------------|
| Premier démarrage | 30-60 secondes |
| Ciel dégagé | 15-30 secondes |
| Nuages/arbres | 30-90 secondes |
| Montagne/vallée | 60-120 secondes |

**C'est normal de voir l'erreur pendant ce temps !**

---

## 🔧 Solutions par ordre de priorité

### Solution 1 : Attendre patiemment
```swift
// Le LocationManager va automatiquement réessayer
// L'erreur .locationUnknown est TEMPORAIRE
```

L'app gère maintenant cette erreur correctement :
- Affiche "Recherche GPS..." dans l'UI
- Continue d'essayer en arrière-plan
- Affiche ✅ "GPS prêt" quand le signal est acquis

### Solution 2 : Vérifier l'environnement

1. **Sortir à l'extérieur**
2. Avoir une **vue dégagée du ciel**
3. **Attendre 30-60 secondes** sans bouger
4. Redémarrer le tracking une fois le signal acquis

### Solution 3 : Vérifier la configuration matérielle

#### Sur Apple Watch GPS seul
```
1. Ouvrir Réglages > Bluetooth sur iPhone
2. Vérifier que la Watch est connectée
3. Garder l'iPhone dans la poche/sac
4. Distance max ~10m
```

#### Sur Apple Watch GPS+Cellular
```
1. Vérifier que le GPS est activé
2. Réglages > Confidentialité > Services de localisation > ACTIVÉ
```

### Solution 4 : Reset des services de localisation

Sur l'iPhone :
```
Réglages > Général > Transférer ou réinitialiser
> Réinitialiser > Réinitialiser les réglages réseau et localisation
```

⚠️ **Attention** : Vous devrez ré-autoriser toutes les apps !

---

## 📊 Codes d'erreur CoreLocation

| Code | Enum | Signification | Gravité |
|------|------|---------------|---------|
| 0 | `.locationUnknown` | GPS cherche signal | ⚠️ Temporaire |
| 1 | `.denied` | Autorisation refusée | ❌ Bloquant |
| 2 | `.network` | Erreur réseau | ⚠️ Vérifier connexion |
| 3 | `.headingFailure` | Erreur boussole | ℹ️ Non-critique |

---

## 🧪 Test de diagnostic

Créez ce fichier pour tester :

```swift
import CoreLocation

class GPSDiagnostic: NSObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    
    func runDiagnostic() {
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.requestWhenInUseAuthorization()
        
        print("🔍 Diagnostic GPS démarré...")
        print("📱 Modèle: \(WKInterfaceDevice.current().model)")
        print("🔋 Batterie: \(WKInterfaceDevice.current().batteryLevel)")
        
        manager.startUpdatingLocation()
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        
        print("✅ GPS SIGNAL ACQUIS!")
        print("📍 Position: \(location.coordinate)")
        print("📏 Précision H: \(location.horizontalAccuracy)m")
        print("📏 Précision V: \(location.verticalAccuracy)m")
        print("⏱️ Timestamp: \(location.timestamp)")
        
        manager.stopUpdatingLocation()
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        if let clError = error as? CLError {
            switch clError.code {
            case .locationUnknown:
                print("⚠️ Recherche de signal... (normal, patience!)")
            case .denied:
                print("❌ BLOQUÉ: Autorisation refusée")
            case .network:
                print("❌ ERREUR: Problème réseau")
            default:
                print("❌ Erreur \(clError.code.rawValue): \(clError.localizedDescription)")
            }
        }
    }
    
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        print("🔐 Autorisation: \(status == .authorizedWhenInUse ? "✅ OK" : "❌ REFUSÉ")")
    }
}
```

---

## 📝 Checklist finale

Avant de lancer une session :

- [ ] Je suis **à l'extérieur**
- [ ] Le **ciel est visible** (pas sous un toit)
- [ ] Mon iPhone est **à proximité** (si Watch GPS seul)
- [ ] Le **Bluetooth est activé** (iPhone et Watch)
- [ ] J'ai **autorisé la localisation** dans l'app
- [ ] J'attends **30-60 secondes** avant de bouger
- [ ] L'indicateur affiche "**GPS prêt**" ✅

---

## 🎿 Cas d'usage : Ski/Randonnée

### Procédure recommandée

1. **Préparer l'app à l'intérieur**
   - Ouvrir l'app
   - Vérifier les autorisations
   - Mais **NE PAS démarrer** l'activité

2. **Sortir dehors**
   - Monter dans la remontée mécanique
   - Attendre en haut de la piste

3. **Démarrer l'activité**
   - Appuyer sur "Démarrer"
   - Attendre 30-60 sec (l'indicateur affiche "Recherche GPS...")
   - Quand "GPS prêt" ✅ apparaît → GO !

4. **Pendant l'activité**
   - Si le GPS se perd temporairement, il se reconnecte automatiquement
   - Les données continuent d'être enregistrées

---

## 🆘 Problème persistant ?

Si après **2 minutes** à l'extérieur le GPS ne fonctionne toujours pas :

1. **Redémarrer la Watch**
   - Maintenir le bouton latéral
   - Glisser "Éteindre"
   - Rallumer

2. **Redémarrer l'iPhone** (si Watch GPS seul)

3. **Vérifier les mises à jour**
   - watchOS à jour ?
   - iOS à jour ?

4. **Contacter le support** si le problème persiste
   - Possible défaut matériel GPS

---

## 📚 Références

- [Apple Developer: Core Location](https://developer.apple.com/documentation/corelocation)
- [Apple Watch GPS capabilities](https://support.apple.com/fr-fr/HT209581)
- [CLError codes reference](https://developer.apple.com/documentation/corelocation/clerror/code)
