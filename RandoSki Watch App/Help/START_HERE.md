# ⚡ Configuration Rapide - 2 Minutes

## 🎯 Actions à Faire MAINTENANT

### 1️⃣ Ajouter HealthKit Capability (30 secondes)
```
Xcode → Target "RandoSki Watch App" → Signing & Capabilities
→ Cliquer "+ Capability"
→ Chercher "HealthKit"
→ Ajouter ✓
```

### 2️⃣ Configurer Info.plist (1 minute)
Ouvrir `Info.plist` de **RandoSki Watch App** et ajouter :

```xml
<key>NSHealthShareUsageDescription</key>
<string>RandoSki a besoin d'accéder à vos données de santé pour afficher votre fréquence cardiaque pendant vos sorties ski.</string>

<key>NSHealthUpdateUsageDescription</key>
<string>RandoSki a besoin d'enregistrer vos séances de ski dans l'app Santé pour suivre vos activités.</string>
```

### 3️⃣ Build sur Apple Watch Réelle (30 secondes)
```
⚠️ PAS LE SIMULATEUR ! HealthKit ne fonctionne pas dans le simulateur.

Xcode → Sélectionner votre Apple Watch comme destination
→ Cmd + R (Run)
→ Accepter les permissions HealthKit sur la Watch
```

## ✅ C'est Tout !

Votre app affiche maintenant la FC réelle ! 🫀

---

## 🔍 Vérification Rapide

L'app fonctionne si vous voyez :

1. ❤️ **Icône cœur rouge** en haut à droite de l'écran pré-activité
2. **Nombre en grand** au centre de l'écran actif (votre FC actuelle)
3. **Logs dans la console** :
   ```
   ✅ HealthKit autorisé
   🫀 Monitoring de la fréquence cardiaque démarré
   💓 FC: 72 bpm
   ```

---

## 🚨 Problème ?

| Symptôme | Solution |
|----------|----------|
| FC = 0 | Attendez 15s, bougez, vérifiez que la Watch est bien au poignet |
| ❌ Pas autorisé | Réglages iPhone > Confidentialité > Santé > RandoSki |
| Erreur compilation | Vérifiez Capability + Info.plist |

---

## 📚 Documentation Complète

- `INTEGRATION_SUMMARY.md` - Vue d'ensemble complète
- `QUICK_START.md` - Guide détaillé
- `HEALTHKIT_SETUP.md` - Configuration approfondie

---

**C'est parti ! 🚀⛷️**
