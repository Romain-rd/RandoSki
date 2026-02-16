# 🎿 RandoSki - Guide de Démarrage Rapide

## ✅ Intégration HealthKit Complétée

Félicitations ! L'intégration HealthKit est maintenant complète. Voici ce qui a été ajouté :

### 📦 Nouveaux Fichiers Créés

1. **HealthKitManager.swift** - Gestionnaire principal HealthKit
   - Monitoring en temps réel de la fréquence cardiaque
   - Autorisation automatique
   - Sauvegarde des workouts

2. **WorkoutManager.swift** - Gestionnaire de session d'entraînement
   - Calcul des statistiques cumulatives
   - Gestion pause/reprise
   - Estimation des calories

3. **HealthKitStatusView.swift** - Vue de statut et debug
   - Vérification des autorisations
   - Affichage de la FC en temps réel
   - Aide au débogage

4. **MainActivityView.swift** - Mise à jour avec HealthKit
   - Affichage de la FC réelle
   - Monitoring automatique

5. **PreActivityView.swift** - Mise à jour avec accès au statut
   - Indicateur HealthKit dans le coin
   - Navigation vers l'écran de statut
   - Bouton désactivé si pas autorisé

## 🚀 Configuration Requise

### Étape 1 : Ajouter la capacité HealthKit

1. Ouvrez votre projet dans Xcode
2. Sélectionnez le target **RandoSki Watch App**
3. Onglet **Signing & Capabilities**
4. Cliquez **+ Capability**
5. Cherchez et ajoutez **HealthKit**

### Étape 2 : Configurer Info.plist

Ajoutez ces deux clés dans votre `Info.plist` (Watch App) :

```xml
<key>NSHealthShareUsageDescription</key>
<string>RandoSki a besoin d'accéder à vos données de santé pour afficher votre fréquence cardiaque pendant vos sorties ski.</string>

<key>NSHealthUpdateUsageDescription</key>
<string>RandoSki a besoin d'enregistrer vos séances de ski dans l'app Santé pour suivre vos activités.</string>
```

Un fichier exemple `Info.plist.example` a été créé pour référence.

### Étape 3 : Tester sur un appareil réel

⚠️ **IMPORTANT** : HealthKit ne fonctionne PAS dans le simulateur watchOS.

Vous DEVEZ tester sur une vraie Apple Watch :

1. Connectez votre Apple Watch à Xcode
2. Sélectionnez-la comme destination de build
3. Lancez l'app
4. Acceptez les permissions HealthKit
5. Démarrez une session

## 🎯 Fonctionnalités Implémentées

### ✅ Écran Pré-Activité
- Indicateur de statut HealthKit (icône cœur)
- Bouton désactivé si HealthKit non autorisé
- Navigation vers l'écran de statut

### ✅ Écran Principal d'Activité
- **Fréquence cardiaque en temps réel** depuis HealthKit
- Monitoring automatique au démarrage
- Arrêt automatique à la fermeture
- Animations de transition numériques

### ✅ Écran de Statut HealthKit
- État d'autorisation
- Disponibilité HealthKit
- FC actuelle en temps réel
- Messages d'aide

## 🔍 Débogage

### Console Logs à Surveiller

Quand tout fonctionne, vous devriez voir :

```
✅ HealthKit autorisé
🫀 Monitoring de la fréquence cardiaque démarré
💓 FC: 142 bpm
💓 FC: 145 bpm
💓 FC: 143 bpm
...
```

### Problèmes Courants

**1. "HealthKit n'est pas disponible"**
- Vérifiez que vous êtes sur un appareil réel, pas le simulateur
- Assurez-vous que la Watch est appairée avec un iPhone

**2. "HealthKit non autorisé"**
- Allez dans l'écran de statut HealthKit
- Vérifiez les permissions dans Réglages > Confidentialité > Santé

**3. "FC reste à 0"**
- Portez la Watch correctement au poignet
- Attendez quelques secondes pour la première lecture
- Démarrez une activité (marchez un peu)

## 📊 Données Collectées

### Lecture (depuis HealthKit)
- 🫀 Fréquence cardiaque en temps réel
- 🔥 Énergie active brûlée
- 📏 Distance parcourue
- 👣 Nombre de pas

### Écriture (vers HealthKit)
- 🏋️ Session d'entraînement complète
- 📅 Date et durée
- 📏 Distance totale
- 🏔️ Dénivelé cumulé
- 🔥 Calories estimées

## 🎨 Interface Utilisateur

### Indicateurs Visuels

**Icône cœur dans PreActivityView :**
- ❤️ Rouge plein = HealthKit autorisé
- 💔 Gris barré = Non autorisé

**Affichage FC :**
- Grand nombre rouge au centre
- Mise à jour en temps réel
- Animation de transition fluide

## 🔜 Prochaines Étapes Suggérées

### Option 1 : Ajouter CoreLocation
- Altitude GPS réelle
- Calcul automatique du dénivelé
- Suivi de parcours
- Vitesse en temps réel

### Option 2 : Zones de Fréquence Cardiaque
- Définir 5 zones (récup, endurance, seuil, VO2max, max)
- Couleurs différentes par zone
- Temps passé dans chaque zone
- Graphique circulaire de distribution

### Option 3 : Session Complète avec WorkoutKit
- Utiliser `WorkoutSession` officiel
- Support du mode Always-On
- Verrouillage d'écran automatique
- Intégration avec Live Activities

### Option 4 : Historique et Statistiques
- SwiftData pour stocker l'historique
- Liste des sessions passées
- Graphiques de progression
- Records personnels

## 📱 Test Rapide

1. **Lancez l'app** sur votre Apple Watch
2. **Vérifiez l'icône cœur** en haut à droite (devrait être rouge ❤️)
3. **Tapez sur l'icône** pour voir l'écran de statut
4. **Vérifiez la FC** - devrait afficher votre rythme cardiaque actuel
5. **Retour** à l'écran principal
6. **Appuyez sur "Démarrer"**
7. **La FC devrait s'afficher** en grand au centre de l'écran actif

## 💡 Astuces

- La montre mesure la FC toutes les 5-10 secondes au repos
- Pendant une activité, les mesures sont plus fréquentes
- Portez la montre bien serrée au poignet pour de meilleurs résultats
- Attendez 10-15 secondes après le démarrage pour la première lecture

## 🐛 Support

Si vous rencontrez des problèmes :

1. Vérifiez la console Xcode pour les logs
2. Consultez l'écran de statut HealthKit dans l'app
3. Testez absolument sur un appareil réel
4. Assurez-vous que les permissions sont bien dans Info.plist

---

**Bonne randonnée ! 🎿⛷️**
