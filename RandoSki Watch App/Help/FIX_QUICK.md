# ⚡ FIX RAPIDE - Info.plist Conflict

## 🎯 Solution en 3 Commandes

```bash
# 1. Aller dans le dossier du projet
cd /Users/romain/Developpement\(Actif\)/RandoSki

# 2. Rendre le script exécutable et le lancer
chmod +x fix_info_plist.sh
./fix_info_plist.sh

# 3. Choisir l'option 1 (Correction automatique complète)
```

## 🔧 Ce que le Script Fait

✅ Sauvegarde votre projet  
✅ Nettoie DerivedData  
✅ Supprime le fichier Info.plist physique (cause du problème)  
✅ Nettoie les références dans project.pbxproj  
✅ Ouvre Xcode automatiquement  

## 📋 Après le Script

Dans Xcode :
1. **⌘ + Shift + K** → Clean Build Folder
2. **⌘ + B** → Build

**✅ PROBLÈME RÉSOLU !**

---

## 🎯 Solution Manuelle (si vous préférez)

### Dans Xcode :

1. **Ouvrir le projet** : `open RandoSki.xcodeproj`
2. **Sélectionner la target** : `RandoSki Watch App` (sidebar gauche)
3. **Onglet "Build Phases"**
4. **Dérouler "Copy Bundle Resources"**
5. **Trouver `Info.plist`** dans la liste
6. **Sélectionner et cliquer sur `-`** (bouton supprimer en bas à gauche)
7. **⌘ + Shift + K** (Clean)
8. **⌘ + B** (Build)

**✅ FAIT !**

---

## 📊 Vérification

Si vous voulez juste vérifier l'état sans rien changer :

```bash
./fix_info_plist.sh
# Choisir option 4 (Vérifier l'état)
```

---

## 💡 Pourquoi Ce Problème ?

**watchOS génère automatiquement Info.plist** depuis les Build Settings.  
Si vous avez **aussi copié Info.plist** dans "Copy Bundle Resources", il y a **CONFLIT**.

**Solution** : Laisser watchOS générer Info.plist automatiquement (standard depuis watchOS 7+).

---

## 🚨 Si Ça Ne Marche Toujours Pas

1. Fermer Xcode complètement
2. Supprimer DerivedData manuellement :
```bash
rm -rf ~/Library/Developer/Xcode/DerivedData/RandoSki-*
```
3. Rouvrir et compiler

---

**Temps estimé : 2 minutes** ⏱️

🎿 Bonne compilation ! ⛷️
