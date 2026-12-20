# Solution de référence du niveau 6.6
cat > ~/outils/releve.sh <<'FIN'
#! /bin/bash
# releve.sh -f <fichier> -l <ligne> -c <colonne> [-s <sep>] [-v]
. "$HOME/outils/libtrace.sh"
nb_lignes() { wc -l < "$1"; }
nieme_ligne() { head -n "$2" "$1" | tail -n 1; }
nb_champs() { echo "$1" | awk -F"$2" '{ print NF }'; }
nieme_champ() { echo "$1" | cut -d"$3" -f"$2"; }
fichier=""; ligne=""; colonne=""; sep=":"
while getopts ":f:l:c:s:v" opt; do
    case $opt in
        f) fichier=$OPTARG ;;
        l) ligne=$OPTARG ;;
        c) colonne=$OPTARG ;;
        s) sep=$OPTARG ;;
        v) V=1 ;;
        \?) err "option inconnue -$OPTARG"; exit 4 ;;
        :) err "l'option -$OPTARG attend une valeur"; exit 4 ;;
    esac
done
if [ -z "$fichier" -o -z "$ligne" -o -z "$colonne" ]; then err "usage : releve.sh -f <fichier> -l <ligne> -c <colonne>"; exit 1; fi
if [ ! -f "$fichier" ]; then err "fichier introuvable : $fichier"; exit 1; fi
if [ "$(nb_lignes "$fichier")" -lt "$ligne" ]; then err "pas de ligne $ligne"; exit 2; fi
contenu=$(nieme_ligne "$fichier" "$ligne")
if [ "$(nb_champs "$contenu" "$sep")" -lt "$colonne" ]; then err "pas de champ $colonne"; exit 3; fi
debug "ligne $ligne, champ $colonne"
nieme_champ "$contenu" "$colonne" "$sep"
FIN
chmod 750 ~/outils/releve.sh
verifier_etape 6.6
