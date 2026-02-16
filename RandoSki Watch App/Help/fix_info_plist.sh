#!/bin/bash

# 🔧 Script de Correction Automatique du Conflit Info.plist
# RandoSki Watch App - Fix Multiple Commands Error

set -e  # Arrêter en cas d'erreur

echo "🔧 RandoSki - Fix Info.plist Conflict"
echo "======================================"
echo ""

# Couleurs pour le terminal
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Variables
PROJECT_DIR="/Users/romain/Developpement(Actif)/RandoSki"
PROJECT_FILE="$PROJECT_DIR/RandoSki.xcodeproj/project.pbxproj"
WATCH_APP_DIR="$PROJECT_DIR/RandoSki Watch App"
INFO_PLIST="$WATCH_APP_DIR/Info.plist"
DERIVED_DATA="$HOME/Library/Developer/Xcode/DerivedData/RandoSki-*"

# Fonction pour vérifier si Xcode est ouvert
check_xcode() {
    if pgrep -x "Xcode" > /dev/null; then
        echo -e "${RED}⚠️  Xcode est ouvert !${NC}"
        echo "   Veuillez fermer Xcode avant de continuer."
        echo ""
        read -p "   Appuyez sur Enter après avoir fermé Xcode..."
    fi
}

# Fonction pour sauvegarder le projet
backup_project() {
    echo -e "${BLUE}📦 Sauvegarde du projet...${NC}"
    cp "$PROJECT_FILE" "$PROJECT_FILE.backup.$(date +%Y%m%d_%H%M%S)"
    echo -e "${GREEN}✅ Sauvegarde créée${NC}"
    echo ""
}

# Fonction pour nettoyer DerivedData
clean_derived_data() {
    echo -e "${BLUE}🧹 Nettoyage DerivedData...${NC}"
    rm -rf $DERIVED_DATA 2>/dev/null || true
    echo -e "${GREEN}✅ DerivedData nettoyé${NC}"
    echo ""
}

# Fonction pour supprimer le fichier Info.plist physique
remove_info_plist() {
    if [ -f "$INFO_PLIST" ]; then
        echo -e "${BLUE}🗑️  Suppression du fichier Info.plist physique...${NC}"
        rm -f "$INFO_PLIST"
        echo -e "${GREEN}✅ Info.plist supprimé${NC}"
        echo ""
    else
        echo -e "${YELLOW}ℹ️  Aucun fichier Info.plist physique trouvé${NC}"
        echo ""
    fi
}

# Fonction pour nettoyer le project.pbxproj
clean_pbxproj() {
    echo -e "${BLUE}🔧 Nettoyage du fichier project.pbxproj...${NC}"
    
    # Créer un fichier temporaire sans les références à Info.plist dans Resources
    # On garde seulement les lignes qui ne contiennent pas "Info.plist" ET "PBXBuildFile" en même temps
    
    # Méthode plus sûre : on commente les lignes problématiques
    sed -i.tmp '/Info\.plist.*in Resources/d' "$PROJECT_FILE"
    rm -f "$PROJECT_FILE.tmp"
    
    echo -e "${GREEN}✅ project.pbxproj nettoyé${NC}"
    echo ""
}

# Menu principal
echo "Que souhaitez-vous faire ?"
echo ""
echo "1) 🚀 Correction automatique complète (recommandé)"
echo "2) 🗑️  Supprimer uniquement le fichier Info.plist physique"
echo "3) 🧹 Nettoyer uniquement DerivedData"
echo "4) 📋 Vérifier l'état du projet"
echo "5) ❌ Annuler"
echo ""
read -p "Votre choix (1-5) : " choice

case $choice in
    1)
        echo ""
        echo -e "${YELLOW}🚀 Correction automatique complète${NC}"
        echo "=================================="
        echo ""
        
        # Vérifier si Xcode est fermé
        check_xcode
        
        # Sauvegarder
        backup_project
        
        # Nettoyer DerivedData
        clean_derived_data
        
        # Supprimer Info.plist physique
        remove_info_plist
        
        # Nettoyer project.pbxproj
        clean_pbxproj
        
        echo -e "${GREEN}✅ Correction terminée !${NC}"
        echo ""
        echo "Prochaines étapes :"
        echo "1. Ouvrir Xcode : open '$PROJECT_DIR/RandoSki.xcodeproj'"
        echo "2. Clean Build Folder : ⌘ + Shift + K"
        echo "3. Build : ⌘ + B"
        echo ""
        
        read -p "Voulez-vous ouvrir Xcode maintenant ? (o/n) : " open_xcode
        if [ "$open_xcode" = "o" ] || [ "$open_xcode" = "O" ]; then
            open "$PROJECT_DIR/RandoSki.xcodeproj"
        fi
        ;;
        
    2)
        echo ""
        remove_info_plist
        echo -e "${GREEN}✅ Terminé${NC}"
        ;;
        
    3)
        echo ""
        clean_derived_data
        echo -e "${GREEN}✅ Terminé${NC}"
        ;;
        
    4)
        echo ""
        echo -e "${BLUE}📋 État du projet${NC}"
        echo "=================="
        echo ""
        
        echo "Fichier Info.plist physique :"
        if [ -f "$INFO_PLIST" ]; then
            echo -e "  ${RED}❌ Existe (peut causer des problèmes)${NC}"
        else
            echo -e "  ${GREEN}✅ N'existe pas (OK)${NC}"
        fi
        echo ""
        
        echo "Références dans project.pbxproj :"
        if grep -q "Info.plist.*in Resources" "$PROJECT_FILE" 2>/dev/null; then
            echo -e "  ${RED}❌ Trouvées (peut causer des problèmes)${NC}"
            echo "     Nombre de références : $(grep -c "Info.plist.*in Resources" "$PROJECT_FILE" 2>/dev/null || echo 0)"
        else
            echo -e "  ${GREEN}✅ Aucune référence problématique${NC}"
        fi
        echo ""
        
        echo "DerivedData :"
        if ls $DERIVED_DATA > /dev/null 2>&1; then
            echo -e "  ${YELLOW}⚠️  Existe (peut contenir des builds anciens)${NC}"
        else
            echo -e "  ${GREEN}✅ Propre${NC}"
        fi
        echo ""
        ;;
        
    5)
        echo ""
        echo "Annulé."
        exit 0
        ;;
        
    *)
        echo ""
        echo -e "${RED}❌ Choix invalide${NC}"
        exit 1
        ;;
esac

echo ""
echo -e "${GREEN}🎉 Script terminé !${NC}"
echo ""
