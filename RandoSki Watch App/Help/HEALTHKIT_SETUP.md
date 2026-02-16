# Configuration HealthKit pour RandoSki

## Étapes de configuration dans Xcode

### 1. Ajouter la capacité HealthKit

1. Sélectionnez votre target **RandoSki Watch App** dans Xcode
2. Allez dans l'onglet **Signing & Capabilities**
3. Cliquez sur **+ Capability**
4. Ajoutez **HealthKit**
5. Cochez **Background Delivery** et **Clinical Health Records** si nécessaire

### 2. Ajouter les descriptions de confidentialité dans Info.plist

Ajoutez ces clés dans le fichier `Info.plist` de votre Watch App :

```xml
<key>NSHealthShareUsageDescription</key>
<string>RandoSki a besoin d'accéder à vos données de santé pour afficher votre fréquence cardiaque pendant vos sorties ski.</string>

<key>NSHealthUpdateUsageDescription</key>
<string>RandoSki a besoin d'enregistrer vos séances de ski dans l'app Santé pour suivre vos activités.</string>
```

### 3. Permissions demandées

L'application demande l'accès à :

**Lecture :**
- 🫀 Fréquence cardiaque (Heart Rate)
- 🔥 Énergie active brûlée (Active Energy Burned)
- 📏 Distance parcourue (Distance Walking Running)
- 👣 Nombre de pas (Step Count)

**Écriture :**
- 🏋️ Workouts (Séances d'entraînement)
- 🫀 Fréquence cardiaque
- 🔥 Énergie active brûlée
- 📏 Distance parcourue

### 4. Test sur un appareil réel

⚠️ **Important :** HealthKit ne fonctionne **pas** dans le simulateur watchOS. Vous devez tester sur une **vraie Apple Watch** pour voir les données de fréquence cardiaque.

### 5. Vérification

Pour vérifier que tout fonctionne :

1. Lancez l'app sur votre Apple Watch
2. Acceptez les autorisations HealthKit
3. Démarrez une session de ski
4. La fréquence cardiaque devrait s'afficher en temps réel
5. Vérifiez dans la console Xcode les messages :
   - ✅ "HealthKit autorisé"
   - 🫀 "Monitoring de la fréquence cardiaque démarré"
   - 💓 "FC: XXX bpm"

## Fonctionnalités implémentées

### HealthKitManager

- ✅ Demande d'autorisation automatique au lancement
- ✅ Monitoring en temps réel de la fréquence cardiaque
- ✅ Gestion du cycle de vie (start/stop)
- ✅ Sauvegarde des workouts dans l'app Santé
- ✅ Support de l'Observable macro (Swift 5.9+)

### MainActivityView

- ✅ Intégration du HealthKitManager
- ✅ Affichage de la FC réelle en temps réel
- ✅ Démarrage/arrêt automatique du monitoring
- ✅ Transition numérique animée pour la FC

## Prochaines étapes

Pour aller plus loin, vous pourriez :

1. **Ajouter CoreLocation** pour l'altitude et le GPS réels
2. **Utiliser WorkoutKit** pour une session d'entraînement complète
3. **Ajouter des zones de fréquence cardiaque** (zone 1-5)
4. **Calculer les calories** en temps réel
5. **Enregistrer le parcours GPS** pour afficher sur une carte
