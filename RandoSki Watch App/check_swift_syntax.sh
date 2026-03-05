#!/bin/bash

# Script pour diagnostiquer les erreurs de compilation Swift
# Usage: ./check_swift_syntax.sh

echo "🔍 Vérification de la syntaxe Swift..."
echo ""

# Liste des fichiers Swift
swift_files=(
    "RandoSkiApp.swift"
    "ContentView.swift"
    "PreActivityView.swift"
    "MainActivityView.swift"
    "HealthKitManager.swift"
    "LocationManager.swift"
    "HealthKitStatusView.swift"
    "StartWorkoutIntent.swift"
    "WorkoutData.swift"
)

# Vérifier chaque fichier
for file in "${swift_files[@]}"; do
    echo "📄 Vérification de $file..."
    
    if [ -f "$file" ]; then
        # Compter les accolades ouvrantes et fermantes
        open_braces=$(grep -o '{' "$file" | wc -l)
        close_braces=$(grep -o '}' "$file" | wc -l)
        
        echo "  Accolades ouvrantes: $open_braces"
        echo "  Accolades fermantes: $close_braces"
        
        if [ "$open_braces" -ne "$close_braces" ]; then
            echo "  ❌ ERREUR: Nombre d'accolades ne correspond pas!"
            echo "  Différence: $((close_braces - open_braces))"
        else
            echo "  ✅ OK"
        fi
        echo ""
    else
        echo "  ⚠️ Fichier non trouvé"
        echo ""
    fi
done

echo "✅ Vérification terminée"
