# 🎛️ Navigation Digital Crown - RandoSki

## Vue d'ensemble

L'application RandoSki utilise la **Digital Crown** pour naviguer entre 3 pages pendant l'enregistrement d'une sortie de ski de randonnée.

---

## 📱 Les 3 pages

### Page 1 : Stats principales 🏔️

**Affichage :**
- ❤️ **Fréquence cardiaque** (gros chiffre, 70pt)
- 🏔️ **Altitude actuelle** (gros chiffre, 70pt)
- ⏱️ **Durée** (en bas à gauche)
- 📈 **Dénivelé positif D+** (en bas à droite)

**Utilisation :**
- Page par défaut au démarrage
- Surveillance continue FC + altitude
- Indicateur GPS en haut si signal faible

---

### Page 2 : Vitesses de montée 📊

**Affichage :**
- 🕐 **Vitesse 5 min** (gros chiffre, 70pt, en m/h)
- 🕒 **Vitesse 15 min** (gros chiffre, 70pt, en m/h)
- ⏱️ **Durée** (en bas à gauche)
- 📈 **Dénivelé positif D+** (en bas à droite)

**Utilisation :**
- Surveiller son rythme de montée
- Comparer vitesse instantanée (5min) vs moyenne (15min)
- Affiche "--" si données insuffisantes

---

### Page 3 : Contrôles ⚙️

**Affichage :**
- ▶️/⏸ **Statut** (ACTIF ou PAUSE)
- ⏱️ **Durée** (très gros, 52pt)
- 🟠 **Bouton Pause/Reprendre**
- 🔴 **Bouton Terminer**

**Utilisation :**
- Mettre en pause l'enregistrement
- Terminer et sauvegarder la session
- Confirmation avant terminaison

---

## 🎮 Navigation

### Avec la Digital Crown

```
Page 1 (Stats) 
    ↓ Tourner la Digital Crown →
Page 2 (Vitesses)
    ↓ Tourner la Digital Crown →
Page 3 (Contrôles)
    ↓ Tourner la Digital Crown →
Page 1 (bouclage)
```

**Avantages :**
- ✅ Précision
- ✅ Facile avec des gants
- ✅ Pas de contact avec l'écran mouillé

### Alternative : Swipe horizontal

Vous pouvez aussi faire glisser votre doigt horizontalement sur l'écran pour changer de page.

---

## 🔵 Indicateur de page

En haut de l'écran, 3 petits points indiquent la page actuelle :

```
⚪ ⚪ ⚫    (Page 3 active)
```

- Point blanc plein = page active
- Points gris = pages inactives
- Discret et non intrusif

---

## 💻 Implémentation technique

### Structure SwiftUI

```swift
TabView(selection: $currentPage) {
    // Page 1
    mainStatsView
        .tag(0)
    
    // Page 2
    secondaryStatsView
        .tag(1)
    
    // Page 3
    controlsView
        .tag(2)
}
.tabViewStyle(.page)  // ← Active la navigation Digital Crown
```

**Explication :**
- `TabView` : Conteneur de pages
- `.tabViewStyle(.page)` : Active le mode "page" avec Digital Crown
- `$currentPage` : Variable qui suit la page active (0, 1 ou 2)
- `.tag()` : Identifie chaque page

---

### Indicateur personnalisé

```swift
HStack(spacing: 4) {
    ForEach(0..<3) { index in
        Circle()
            .fill(currentPage == index ? Color.white : Color.white.opacity(0.3))
            .frame(width: 4, height: 4)
            .animation(.easeInOut(duration: 0.2), value: currentPage)
    }
}
```

**Explication :**
- 3 cercles (un par page)
- Blanc opaque pour la page active
- Blanc transparent (30%) pour les autres
- Animation douce lors du changement

---

## 🎯 Bonnes pratiques

### ✅ DO

- Utiliser la Digital Crown en conditions réelles (gants, ski)
- Mettre les infos critiques sur Page 1 (vue par défaut)
- Garder un nombre de pages limité (3-4 max)
- Indicateur discret mais visible

### ❌ DON'T

- Trop de pages (fatigue utilisateur)
- Navigation obligatoire pour accéder aux contrôles
- Indicateur trop gros ou distrayant
- Animations lentes ou lourdes

---

## 🧪 Tests

### Checklist de validation

- [ ] Digital Crown fait défiler fluide entre les 3 pages
- [ ] Swipe horizontal fonctionne aussi
- [ ] Indicateur de page se met à jour
- [ ] Animations fluides (pas de lag)
- [ ] Test avec gants épais
- [ ] Test avec écran mouillé (neige)
- [ ] Test en mouvement (ski)

### Conditions réelles

**Scénario 1 : Montée**
1. Page 1 : Surveiller FC (éviter zone rouge)
2. Digital Crown → Page 2 : Vérifier vitesse
3. Retour Page 1 : Continuer surveillance

**Scénario 2 : Pause repas**
1. Digital Crown → Page 3
2. Appuyer sur "Pause"
3. Manger, se reposer
4. Appuyer sur "Reprendre"
5. Digital Crown → Page 1

**Scénario 3 : Fin de sortie**
1. Digital Crown → Page 3
2. Appuyer sur "Terminer"
3. Confirmer
4. Session sauvegardée dans Santé

---

## 🔧 Amélioration future : Feedback haptique

Pour rendre l'expérience encore meilleure, vous pouvez ajouter une vibration lors du changement de page :

```swift
.onChange(of: currentPage) { oldValue, newValue in
    WKInterfaceDevice.current().play(.click)
}
```

**Impact :**
- Retour tactile immédiat
- Meilleure perception du changement
- Fonctionne même avec gants épais

⚠️ **Note :** Fonctionne uniquement sur appareil réel (pas le simulateur)

---

## 📊 Statistiques d'utilisation

Lors d'une sortie typique de 3h :

| Action | Fréquence estimée |
|--------|-------------------|
| Consultation Page 1 | ~95% du temps |
| Consultation Page 2 | ~4% du temps (5-10 fois) |
| Consultation Page 3 | ~1% du temps (pause + fin) |

**Conclusion :** Page 1 doit contenir les infos les plus importantes !

---

## ✅ Résumé

Votre application RandoSki utilise :
- ✅ **3 pages** : Stats / Vitesses / Contrôles
- ✅ **Navigation Digital Crown** : Fluide et pratique
- ✅ **Indicateur discret** : 3 points en haut
- ✅ **Code simple** : TabView + .tabViewStyle(.page)

**Aucune autre page n'existe dans le projet.** Les mentions de versions V2, Enhanced, ou pages supplémentaires (zones FC, carte) dans d'autres documents sont des exemples ou des expérimentations qui ne sont pas utilisés dans votre version de production.

---

*Dernière mise à jour : 18 février 2026*  
*Fichier source : `MainActivityView.swift`*
