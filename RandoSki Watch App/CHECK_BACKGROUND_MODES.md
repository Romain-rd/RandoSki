# 🔧 Vérification des Background Modes

## 🎯 Objectif

Vérifier que `workout-processing` est activé pour permettre au bouton Action de fonctionner correctement.

---

## 📋 Méthode 1 : Interface Xcode (Recommandée)

### Étapes :

1. **Ouvrir le projet** dans Xcode
   ```bash
   open RandoSki.xcodeproj
   ```

2. **Sélectionner la target Watch App** :
   - Dans le navigateur de projet (gauche), cliquer sur le fichier projet **RandoSki** (tout en haut avec l'icône bleue)
   - Dans la section **TARGETS**, sélectionner **RandoSki Watch App**

3. **Onglet "Signing & Capabilities"** (en haut)

4. **Vérifier "Background Modes"** :
   - Si vous voyez une section **Background Modes** :
     - ✅ Vérifier que **"Workout Processing"** est **coché**
     - ✅ Devrait ressembler à :
       ```
       Background Modes
       ☑️ Workout Processing
       ```
   
   - Si vous **ne voyez pas** la section **Background Modes** :
     - Cliquer sur **+ Capability** (en haut à gauche)
     - Chercher **"Background Modes"**
     - Double-cliquer pour l'ajouter
     - Cocher **"Workout Processing"**

---

## 📋 Méthode 2 : Vérification dans les Fichiers de Configuration

### Pour les projets modernes (sans Info.plist physique) :

1. **Dans Xcode**, même écran que ci-dessus
2. **Onglet "Info"** (à côté de Signing & Capabilities)
3. **Chercher** `WKBackgroundModes` dans la liste
4. **Devrait contenir** : `workout-processing`

### Si vous avez un Info.plist :

⚠️ **Attention** : watchOS génère normalement Info.plist automatiquement. Si vous en avez un, cela peut causer des conflits (voir `FIX_QUICK.md`).

Si vous insistez pour utiliser un Info.plist physique :

```xml
<key>WKBackgroundModes</key>
<array>
    <string>workout-processing</string>
</array>
```

---

## 🧪 Test de Validation

Une fois configuré, tester :

1. **Clean Build** :
   ```
   ⌘ + Shift + K
   ```

2. **Build** :
   ```
   ⌘ + B
   ```

3. **Déployer** sur Apple Watch

4. **Tester le bouton Action** :
   - Démarrer un workout
   - Appuyer sur le bouton Action (bouton orange sur Apple Watch Ultra, ou bouton latéral)
   - Vérifier que la pause fonctionne
   - Appuyer à nouveau pour reprendre

---

## 🔍 Logs à Surveiller

Dans la **console Xcode** (⌘ + Shift + Y), vous devriez voir :

```
🎯 Intent Démarrage reçu
🏔️ Session workout démarrée - Sports de neige
✅ Collecte de données démarrée
✅ Session HealthKit démarrée
✅ GPS démarré
✅ Intent Démarrage prêt - Bouton Action configuré
```

Puis au clic sur le bouton Action :

```
🎮 Intent Pause reçu du bouton Action
⏸️ Exécution de la pause...
🔄 Changement d'état workout: running → paused
```

**❌ Si vous voyez** :
```
Got no sessions back from -[CSLSSessionService existingRunningSessions:]
```

→ Cela signifie que `workout-processing` **n'est pas activé** ou que la session n'a pas démarré correctement.

---

## 📱 Différence selon les Modèles de Montre

### Apple Watch Ultra (1 & 2)
- **Bouton Action** : Le gros bouton **orange** sur le côté gauche
- Personnalisable dans Réglages > Bouton Action

### Apple Watch Series 9 / SE / Modèles antérieurs
- **Bouton latéral** : Le bouton principal (pas la Digital Crown)
- Appui long pour voir les actions disponibles

---

## ✅ Résultat Attendu

Après activation de `workout-processing` :

- ✅ Le workout continue en arrière-plan (Digital Crown appuyée)
- ✅ Le bouton Action met en pause/reprend instantanément
- ✅ Les données HealthKit et GPS continuent en arrière-plan
- ✅ Plus de message d'erreur "Got no sessions back"

---

## 🚨 Dépannage

### Le bouton Action ne répond pas

1. **Vérifier** que `workout-processing` est bien activé
2. **Clean + Rebuild** :
   ```
   ⌘ + Shift + K
   rm -rf ~/Library/Developer/Xcode/DerivedData/RandoSki-*
   ⌘ + B
   ```
3. **Redémarrer l'Apple Watch** (rare mais peut aider)

### La pause ne fonctionne pas

1. **Vérifier les logs** dans la console Xcode
2. **S'assurer** que la session HealthKit a bien démarré :
   ```
   🏔️ Session workout démarrée
   ✅ Collecte de données démarrée
   ```

---

🎿 **Configuration terminée !** ⛷️

_Guide créé le 5 mars 2026_
