# 👑 Guide de Navigation avec la Digital Crown

## Vue d'ensemble

L'application RandoSki permet de naviguer entre les différents écrans d'enregistrement en utilisant la **Digital Crown** de l'Apple Watch. Cette fonctionnalité offre une navigation fluide et intuitive sans avoir à toucher l'écran, ce qui est idéal pendant une activité sportive.

---

## 🎯 Fonctionnalités implémentées

### ✅ Navigation automatique avec la Digital Crown

Grâce à l'utilisation de `TabView` avec le style `.page`, la navigation est **automatiquement gérée par watchOS** :

```swift
TabView(selection: $currentPage) {
    // Pages...
}
.tabViewStyle(.page)
```

**Modes de navigation disponibles :**
- 🔄 **Digital Crown** : Rotation pour passer d'une page à l'autre
- 👆 **Swipe** : Glissement horizontal sur l'écran
- 🎯 **Direct** : Modification programmatique de `currentPage`

---

## 📱 Organisation des pages

### MainActivityView (3 pages)

| Page | Contenu | Accès |
|------|---------|-------|
| **1** 🏔️ | Stats principales (FC + Altitude) | Page par défaut |
| **2** 📊 | Vitesses de montée (5min + 15min) | Digital Crown → |
| **3** ⚙️ | Contrôles (Pause/Terminer) | Digital Crown → |

### MainActivityViewV2 (4 pages)

| Page | Contenu | Accès |
|------|---------|-------|
| **1** 🕐 | Heure + FC + Altitude | Page par défaut |
| **2** ❤️ | Zones de fréquence cardiaque | Digital Crown → |
| **3** 📊 | Statistiques détaillées | Digital Crown → |
| **4** 🗺️ | Carte (à venir) | Digital Crown → |

---

## 🎨 Indicateur de page

Un indicateur visuel discret a été ajouté en haut de l'écran pour montrer la page actuelle :

```swift
private var pageIndicator: some View {
    HStack(spacing: 4) {
        ForEach(0..<3) { index in
            Circle()
                .fill(currentPage == index ? Color.white : Color.white.opacity(0.3))
                .frame(width: 4, height: 4)
                .animation(.easeInOut(duration: 0.2), value: currentPage)
        }
    }
}
```

**Caractéristiques :**
- ⚪ Point blanc pour la page active
- 🔘 Points gris translucides pour les autres pages
- ✨ Animation fluide lors du changement
- 📏 Taille minimale (4×4 pts) pour ne pas distraire

---

## 💡 Expérience utilisateur

### Avantages de la Digital Crown

1. **🧤 Utilisation avec des gants**
   - Pas besoin de toucher l'écran tactile
   - Navigation précise même avec des moufles

2. **💧 Conditions humides**
   - Fonctionne même si l'écran est mouillé
   - Pas de problème avec la transpiration

3. **🎿 Pendant l'effort**
   - Navigation sans interrompre le mouvement
   - Plus stable que le swipe en mouvement

4. **🔋 Économie d'énergie**
   - Moins de contacts avec l'écran
   - Meilleure autonomie de la batterie

---

## ⚙️ Configuration avancée (optionnelle)

### Option 1 : Navigation circulaire

Pour permettre de revenir à la première page depuis la dernière :

```swift
@State private var currentPage = 0
let totalPages = 3

var body: some View {
    TabView(selection: $currentPage) {
        // Pages...
    }
    .tabViewStyle(.page)
    .onChange(of: currentPage) { oldValue, newValue in
        // Navigation circulaire
        if newValue >= totalPages {
            currentPage = 0
        } else if newValue < 0 {
            currentPage = totalPages - 1
        }
    }
}
```

### Option 2 : Indicateur avec icônes

Pour une identification plus rapide des pages :

```swift
private var enhancedPageIndicator: some View {
    HStack(spacing: 6) {
        pageIcon("heart.fill", isActive: currentPage == 0)
        pageIcon("chart.line.uptrend.xyaxis", isActive: currentPage == 1)
        pageIcon("gearshape.fill", isActive: currentPage == 2)
    }
}

private func pageIcon(_ systemName: String, isActive: Bool) -> some View {
    Image(systemName: systemName)
        .font(.system(size: 8))
        .foregroundStyle(isActive ? .white : .white.opacity(0.3))
        .animation(.easeInOut(duration: 0.2), value: isActive)
}
```

### Option 3 : Vibration haptique

Pour confirmer le changement de page :

```swift
import WatchKit

.onChange(of: currentPage) { oldValue, newValue in
    // Vibration légère à chaque changement
    WKInterfaceDevice.current().play(.click)
}
```

### Option 4 : Transition personnalisée

Pour des animations plus sophistiquées :

```swift
TabView(selection: $currentPage) {
    // Pages...
}
.tabViewStyle(.page)
.animation(.smooth(duration: 0.3), value: currentPage)
```

---

## 🧪 Tests recommandés

### Scénarios de test

1. **Navigation de base**
   - ✅ Tourner la Digital Crown vers la droite (page suivante)
   - ✅ Tourner la Digital Crown vers la gauche (page précédente)
   - ✅ Vérifier l'indicateur de page

2. **Limites**
   - ✅ Essayer d'aller au-delà de la dernière page
   - ✅ Essayer d'aller avant la première page
   - ✅ Vérifier que ça reste stable

3. **Gestes alternatifs**
   - ✅ Swipe horizontal
   - ✅ Vérifier que les deux méthodes fonctionnent
   - ✅ Tester la cohérence de l'indicateur

4. **Performance**
   - ✅ Navigation rapide entre pages
   - ✅ Pas de lag ou de freeze
   - ✅ Animations fluides

5. **En conditions réelles**
   - 🧤 Avec des gants
   - 💧 Avec de l'eau sur l'écran
   - 🏃 En mouvement

---

## 🎯 Bonnes pratiques

### Design des pages

1. **Cohérence visuelle**
   - Même structure de base pour toutes les pages
   - Stats du bas identiques (Durée + D+)
   - Palette de couleurs cohérente

2. **Hiérarchie de l'information**
   - Page 1 : Stats les plus importantes
   - Page 2 : Stats secondaires mais utiles
   - Page 3 : Contrôles et actions

3. **Lisibilité**
   - Textes suffisamment gros
   - Contraste élevé
   - Pas de surcharge d'information

### Performance

1. **Optimisation des vues**
   ```swift
   // ✅ Bon : calcul léger
   var heartRate: Int {
       Int(healthKitManager.heartRate.rounded())
   }
   
   // ❌ À éviter : calcul lourd
   var body: some View {
       // Ne pas faire de calculs lourds ici
   }
   ```

2. **Mise à jour sélective**
   ```swift
   // Mettre à jour seulement ce qui change
   .onChange(of: heartRate) { oldValue, newValue in
       // Traitement spécifique
   }
   ```

3. **Lazy loading** (si nécessaire)
   ```swift
   TabView {
       // Les vues sont chargées à la demande
   }
   ```

---

## 📊 Métriques d'usage

Données attendues après utilisation :
- **Page la plus consultée** : Page 1 (stats principales) - ~70%
- **Navigation typique** : 1 → 2 → 1 (aller-retour)
- **Accès aux contrôles** : Page 3 - ~5% du temps
- **Fréquence de navigation** : 2-3 fois par minute en moyenne

---

## 🔮 Améliorations futures

### Idées à explorer

1. **Navigation contextuelle**
   - Afficher automatiquement la page pertinente selon la phase (montée → page vitesse)

2. **Personnalisation**
   - Permettre de réorganiser les pages
   - Choisir quelles stats afficher

3. **Widgets**
   - Complications watchOS pour accès rapide
   - Live Activities pour l'écran de verrouillage

4. **Gestures avancés**
   - Double-tap pour revenir à la page 1
   - Long-press pour verrouiller la page

---

## ✅ Checklist d'implémentation

- [x] TabView avec style `.page`
- [x] État `currentPage` pour le suivi
- [x] Tag unique pour chaque page
- [x] Indicateur visuel de page
- [x] Animation fluide entre pages
- [ ] Tests avec gants (à faire en conditions réelles)
- [ ] Tests en mouvement (à faire en sortie ski)
- [ ] Feedback utilisateur (à collecter)

---

## 🐛 Dépannage

### Problème : La Digital Crown ne navigue pas

**Causes possibles :**
- `.tabViewStyle(.page)` manquant
- Conflits avec d'autres gestures
- Problème avec les tags

**Solution :**
```swift
TabView(selection: $currentPage) {
    view1.tag(0)
    view2.tag(1)
    view3.tag(2)
}
.tabViewStyle(.page)  // ← Ne pas oublier !
```

### Problème : L'indicateur ne se met pas à jour

**Solution :**
```swift
// Vérifier que currentPage est bien @State
@State private var currentPage = 0

// Vérifier l'animation
.animation(.easeInOut(duration: 0.2), value: currentPage)
```

### Problème : Navigation trop sensible

**Solution :**
```swift
// Ajouter un threshold (nécessite un gesture custom)
.gesture(
    DragGesture(minimumDistance: 30)
        .onEnded { value in
            // Navigation seulement si swipe > 30pt
        }
)
```

---

*Dernière mise à jour : 18 février 2026*
*Compatible avec watchOS 10+*
