# 🚀 Configuration GPS - Guide Rapide

## ⚠️ IMPORTANT : Permissions requises

Pour que le GPS fonctionne, vous DEVEZ ajouter ces permissions dans votre `Info.plist`.

## 📝 Étape 1 : Ouvrir Info.plist

1. Dans Xcode, sélectionnez le fichier **Info.plist** de votre target **RandoSki Watch App**
2. Vous pouvez aussi cliquer sur le target > onglet **Info**

## 📝 Étape 2 : Ajouter les permissions

### Option A : Via l'interface graphique (recommandé)

Cliquez sur le `+` et ajoutez ces 3 clés :

| Clé | Valeur |
|-----|--------|
| **Privacy - Location When In Use Usage Description** | `RandoSki a besoin de votre position pour enregistrer votre parcours, l'altitude et le dénivelé pendant vos sorties de ski de randonnée.` |
| **Privacy - Location Always and When In Use Usage Description** | `RandoSki enregistre votre position même en arrière-plan pour capturer l'intégralité de votre parcours.` |
| **Required background modes** | Ajoutez un item : `location` |

### Option B : Via le code source

Clic droit sur `Info.plist` > **Open As** > **Source Code**, puis copiez-collez :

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

## ✅ Étape 3 : Vérifier

Après avoir ajouté les permissions, vous devriez voir dans Info.plist :

```
Privacy - Location When In Use Usage Description: RandoSki a besoin de...
Privacy - Location Always and When In Use Usage Description: RandoSki enregistre...
Required background modes: 
    - location
```

## 🎯 Étape 4 : Build & Run

1. **Build** l'application (`Cmd + B`)
2. **Run** sur votre Apple Watch (`Cmd + R`)
3. Au premier lancement, acceptez les permissions GPS
4. Le bouton "Démarrer" s'activera

## 🧪 Test GPS

### Sur Simulateur
Le GPS fonctionne partiellement :
- ✅ Les permissions peuvent être testées
- ✅ Vous pouvez simuler une position : **Debug** > **Simulate Location**
- ⚠️ Les données peuvent être imprécises

### Sur Apple Watch Réelle
GPS complet :
- ✅ Position GPS précise
- ✅ Altitude barométrique (Series 3+)
- ✅ Tracking en arrière-plan
- ✅ Toutes les fonctionnalités

## 📍 Données GPS Disponibles

Une fois configuré, vous aurez accès à :

- **Altitude** en temps réel
- **Dénivelé positif (D+)** calculé automatiquement
- **Dénivelé négatif (D-)** calculé automatiquement
- **Distance** parcourue
- **Vitesse** actuelle et maximale
- **Coordonnées GPS** (latitude/longitude)
- **Tracé complet** du parcours

## ❓ Dépannage

### Le bouton "Démarrer" reste désactivé
- Vérifiez que les permissions sont bien ajoutées dans Info.plist
- Relancez l'application
- Acceptez les permissions GPS quand elles sont demandées

### "GPS en attente" en orange
- Normal au premier lancement
- Attendez quelques secondes que le GPS se connecte
- Assurez-vous d'être à l'extérieur ou près d'une fenêtre

### Aucune autorisation GPS demandée
- Vérifiez que `NSLocationWhenInUseUsageDescription` est bien dans Info.plist
- Clean Build Folder (`Cmd + Shift + K`)
- Rebuild (`Cmd + B`)

### Données GPS à 0
- Le GPS peut prendre 10-30 secondes pour se connecter
- Assurez-vous d'être à l'extérieur
- Sur simulateur, utilisez **Debug** > **Simulate Location**

## 🎉 C'est prêt !

Votre application peut maintenant :
- ✅ Demander l'autorisation GPS
- ✅ Tracker votre position en temps réel
- ✅ Calculer altitude, distance et dénivelé
- ✅ Enregistrer votre parcours complet

**Bon ski ! 🎿⛷️**

---

Pour plus de détails, consultez **LOCATION_SETUP.md**
