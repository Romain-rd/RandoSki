# 🔧 FIX: Conflit Info.plist - Solution Automatique

## ❌ Erreur Détectée
```
Multiple commands produce Info.plist
Target 'RandoSki Watch App' has copy command AND process command
```

## ✅ Solution Automatique

### Étape 1 : Ouvrir le Projet
```bash
# Dans le terminal, ouvrir le projet
cd /Users/romain/Developpement\(Actif\)/RandoSki
open RandoSki.xcodeproj
```

### Étape 2 : Nettoyer les Build Phases (2 clics)

**Dans Xcode :**

1. **Sélectionner la target** → `RandoSki Watch App` (dans la sidebar gauche)
2. **Onglet "Build Phases"** (en haut)
3. **Dérouler "Copy Bundle Resources"** (cliquer sur le triangle)
4. **Chercher `Info.plist`** dans la liste
5. **Sélectionner Info.plist** → Cliquer sur le bouton **`-`** (en bas à gauche)
6. **⌘ + B** pour compiler

### Étape 3 : Vérifier la Configuration

**Dans "Build Settings" :**
1. Target `RandoSki Watch App` → **Build Settings**
2. Chercher **"Generate Info.plist File"**
3. S'assurer que c'est sur **`YES`** (recommandé pour watchOS 7+)

---

## 🎯 Pourquoi ce Problème ?

watchOS génère automatiquement `Info.plist` depuis les paramètres du projet.  
Si vous avez **aussi** copié `Info.plist` dans "Copy Bundle Resources", il y a **CONFLIT**.

---

## ⚡ Solution Ultra-Rapide (si l'étape 2 ne marche pas)

### Option A : Supprimer le Fichier Physique (Recommandé)

Si vous avez un fichier `Info.plist` dans votre dossier Watch App :

```bash
# Dans le terminal
cd /Users/romain/Developpement\(Actif\)/RandoSki
rm -f "RandoSki Watch App/Info.plist"  # Supprimer le fichier
```

Puis dans Xcode :
1. **File → Add Files to "RandoSki"...** → Ne **PAS** ajouter Info.plist
2. **Build Settings** → "Generate Info.plist File" → **YES**
3. **⌘ + Shift + K** (Clean Build Folder)
4. **⌘ + B** (Build)

### Option B : Modifier Manuellement le project.pbxproj

**⚠️ ATTENTION : Fermer Xcode d'abord !**

```bash
# 1. Fermer Xcode complètement

# 2. Ouvrir le fichier projet
cd /Users/romain/Developpement\(Actif\)/RandoSki
nano RandoSki.xcodeproj/project.pbxproj

# 3. Chercher cette ligne (Ctrl+W pour chercher) :
# Chercher : "Info.plist" dans "PBXBuildFile" ou "PBXResourcesBuildPhase"

# 4. Supprimer TOUTES les lignes qui contiennent :
#    - Info.plist ET PBXBuildFile
#    - Exemple :
#      ABC123DEF456 /* Info.plist in Resources */ = {...};

# 5. Sauvegarder (Ctrl+O puis Enter) et quitter (Ctrl+X)

# 6. Rouvrir Xcode
open RandoSki.xcodeproj

# 7. Compiler
# ⌘ + Shift + K (Clean)
# ⌘ + B (Build)
```

---

## 📋 Checklist de Vérification

Après la correction, vérifier que :

- [ ] **Build Settings** → "Generate Info.plist File" = `YES`
- [ ] **Build Phases** → "Copy Bundle Resources" ne contient **PAS** Info.plist
- [ ] Le dossier physique ne contient **PAS** de fichier `Info.plist` manuel
- [ ] La compilation fonctionne (**⌘ + B**)

---

## 🎯 Configuration Recommandée (watchOS 7+)

### ✅ Moderne (Recommandé)
```
Generate Info.plist File: YES
Info.plist File: (vide ou auto-généré)
Copy Bundle Resources: SANS Info.plist
```

### ❌ Ancien Style (Ne PAS utiliser)
```
Generate Info.plist File: NO
Info.plist File: RandoSki Watch App/Info.plist
Copy Bundle Resources: Info.plist inclus
```

---

## 🚀 Après la Correction

Compiler et vérifier que tout fonctionne :

```bash
# Nettoyer complètement
⌘ + Shift + K

# Compiler
⌘ + B

# Si ça marche :
✅ Problème résolu !

# Si erreur persiste :
→ Voir Option B ci-dessus (modification manuelle)
```

---

## 💡 Note Importante

**watchOS moderne utilise la génération automatique d'Info.plist.**  
Toutes les configurations (Bundle ID, version, permissions) se font via :
- **Build Settings** (identifiants)
- **Info** tab de la target (permissions, capabilities)

Plus besoin de fichier Info.plist physique ! 🎉

---

## 📞 Si le Problème Persiste

1. **Fermer Xcode**
2. **Supprimer DerivedData** :
```bash
rm -rf ~/Library/Developer/Xcode/DerivedData/RandoSki-*
```
3. **Rouvrir le projet**
4. **Clean Build Folder** (⌘ + Shift + K)
5. **Build** (⌘ + B)

---

**Bonne compilation ! 🎿⛷️**
