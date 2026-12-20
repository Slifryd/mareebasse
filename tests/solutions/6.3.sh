# Solution de référence du niveau 6.3
cat > ~/outils/trier_piece.sh <<'FIN'
#! /bin/bash
if [ $# -eq 0 ]; then
    echo "usage : trier_piece.sh <chemin>...   ou   trier_piece.sh --menu" 1>&2
    exit 1
fi
if [ "$1" = "--menu" ]; then
    cat << MENU
=== Tri des pièces ===
1) trier un dossier
2) afficher l'aide
q) quitter
MENU
    read choix
    case "$choix" in
        1) echo "tri demandé" ;;
        2) echo "aide demandée" ;;
        q | Q) echo "au revoir" ;;
        *) echo "choix inconnu" ;;
    esac
    exit 0
fi
for f in "$@"; do
    if [ -L "$f" ]; then v="lien"
    elif [ ! -e "$f" ]; then v="absent"
    elif [ -d "$f" -a -k "$f" ]; then v="collant"
    elif [ -d "$f" ]; then v="repertoire"
    elif [ ! -s "$f" ]; then v="vide"
    elif [ -u "$f" ]; then v="suid"
    elif [ -g "$f" ]; then v="sgid"
    elif [ ! -r "$f" ]; then v="illisible"
    elif [ -x "$f" ]; then v="executable"
    else
        ext=$(expr "$(basename "$f")" : '.*\.\(.*\)')
        if [ -n "$ext" ]; then v="ordinaire (.$ext)"; else v="ordinaire (sans extension)"; fi
    fi
    echo "$f : $v"
done
FIN
chmod 750 ~/outils/trier_piece.sh
verifier_etape 6.3
