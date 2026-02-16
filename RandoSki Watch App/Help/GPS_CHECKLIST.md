# ✅ CHECKLIST - Configuration GPS

Suivez ces étapes pour activer le GPS dans votre application RandoSki.

## 📋 Étape 1 : Ajouter les Permissions (OBLIGATOIRE)

### Dans Xcode :
1. ☐ Ouvrir le fichier **Info.plist** du target **RandoSki Watch App**
2. ☐ Cliquer sur le bouton `+` pour ajouter une nouvelle clé
3. ☐ Ajouter `Privacy - Location When In Use Usage Description`
4. ☐ Valeur : `RandoSki a besoin de votre position pour enregistrer votre parcours, l'altitude et le dénivelé pendant vos sorties de ski de randonnée.`
5. ☐ Cliquer à nouveau sur `+`
6. ☐ Ajouter `Privacy - Location Always and When In Use Usage Description`
7. ☐ Valeur : `RandoSki enregistre votre position même en arrière-plan pour capturer l'intégralité de votre parcours.`
8. ☐ Cliquer à nouveau sur `+`
9. ☐ Ajouter `Required background modes`
10. ☐ Développer et ajouter un item : `location`

### Vérification :
☐ Vous devriez voir dans Info.plist :
```
Privacy - Location When In Use Usage Description: RandoSki a besoin de...
Privacy - Location Always and When In Use Usage Description: RandoSki enregistre...
Required background modes:
    • location
```

---

## 📋 Étape 2 : Build & Test

### Build
1. ☐ Clean Build Folder : `Cmd + Shift + K`
2. ☐ Build : `Cmd + B`
3. ☐ Vérifier qu'il n'y a pas d'erreurs

### Lancer sur Apple Watch
1. ☐ Sélectionner votre Apple Watch comme destination
2. ☐ Run : `Cmd + R`
3. ☐ Attendre que l'app se lance

### Premier Lancement
1. ☐ Accepter l'autorisation HealthKit
2. ☐ Accepter l'autorisation GPS/Localisation
3. ☐ Vérifier que "GPS Prêt" s'affiche en vert
4. ☐ Le bouton "Démarrer" doit être actif (opacité 100%)

---

## 📋 Étape 3 : Test GPS

### Sur Simulateur (optionnel)
1. ☐ Lancer l'app sur simulateur watchOS
2. ☐ Debug > Simulate Location > Apple (ou autre)
3. ☐ Vérifier que l'altitude et la position changent

### Sur Apple Watch Réelle (recommandé)
1. ☐ Sortir à l'extérieur (ou près d'une fenêtre)
2. ☐ Lancer l'application
3. ☐ Accepter les autorisations
4. ☐ Attendre 10-30 secondes pour connexion GPS
5. ☐ "GPS Prêt" doit s'afficher en vert
6. ☐ Cliquer sur "Démarrer"
7. ☐ Vérifier que les données s'affichent :
   - ☐ Altitude change
   - ☐ Distance augmente quand vous bougez
   - ☐ D+ augmente quand vous montez
   - ☐ Vitesse s'affiche

---

## 📋 Étape 4 : Vérification Fonctionnelle

### Écran Pré-Activité
- ☐ "GPS Prêt" en vert (avec animation)
- ☐ Précision GPS affichée (±10m par exemple)
- ☐ Bouton "Démarrer" actif

### Écran Activité Principale
- ☐ Altitude affichée en orange (change quand vous bougez)
- ☐ D+ affiché en bleu en bas à droite
- ☐ Distance calculée (page 2)

### Page Statistiques (swiper à gauche)
- ☐ Distance : "X.XX km"
- ☐ Vitesse moy : "X.X km/h"
- ☐ Altitude min/max
- ☐ D- (dénivelé négatif)

### Pause
- ☐ GPS se met en pause
- ☐ "Reprendre" réactive le GPS
- ☐ "Terminer" arrête le GPS

---

## 🐛 Dépannage

### Le bouton "Démarrer" reste grisé
☐ Vérifiez que les permissions sont dans Info.plist
☐ Relancez l'application
☐ Sur appareil réel, vérifiez dans Réglages > Confidentialité > Localisation

### "GPS en attente" reste orange
☐ Attendez 10-30 secondes
☐ Sortez à l'extérieur
☐ Assurez-vous d'avoir accepté l'autorisation GPS
☐ Redémarrez l'Apple Watch

### Altitude reste à 0
☐ GPS peut prendre du temps à se connecter
☐ Vérifiez que vous êtes à l'extérieur
☐ Sur simulateur, utilisez Debug > Simulate Location

### Distance ne bouge pas
☐ Le filtre GPS est de 5m minimum
☐ Bougez plus loin pour voir la distance augmenter
☐ Sur simulateur, la distance peut ne pas fonctionner correctement

### Erreurs de compilation
☐ Clean Build Folder : `Cmd + Shift + K`
☐ Vérifiez que tous les fichiers sont ajoutés au target
☐ Rebuild : `Cmd + B`

---

## 📚 Documentation Supplémentaire

Si vous avez besoin d'aide :

- **GPS_QUICK_SETUP.md** - Guide rapide (5 min)
- **LOCATION_SETUP.md** - Documentation complète
- **GPS_INTEGRATION_SUMMARY.md** - Résumé technique
- **LocationManager.swift** - Code source commenté

---

## ✅ Tout Fonctionne ?

Si vous avez coché toutes les cases, félicitations ! 🎉

Votre application RandoSki est maintenant équipée de :
- ✅ GPS temps réel
- ✅ Altitude barométrique
- ✅ Calcul automatique du dénivelé
- ✅ Distance et vitesse
- ✅ Tracé GPS complet

**Prêt pour votre première sortie ! 🎿⛷️🏔️**

---

## 🚀 Prochaines Améliorations

Fonctionnalités à ajouter ensuite :
- [ ] Afficher la carte avec tracé GPS (MapKit)
- [ ] Sauvegarder les workouts dans HealthKit
- [ ] Export GPX du parcours
- [ ] Historique des sorties

**Bon ski ! 🎿**
