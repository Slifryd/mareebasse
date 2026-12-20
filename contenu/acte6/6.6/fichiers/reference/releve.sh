#! /bin/bash
# Solution de référence de releve.sh
fichier=""; ligne=""; colonne=""; sep=":"; verbeux=0
while getopts ":f:l:c:s:v" opt; do
    case $opt in
        f) fichier=$OPTARG ;;
        l) ligne=$OPTARG ;;
        c) colonne=$OPTARG ;;
        s) sep=$OPTARG ;;
        v) verbeux=1 ;;
        \?) echo "releve.sh : option inconnue -$OPTARG" 1>&2; exit 4 ;;
        :) echo "releve.sh : l'option -$OPTARG attend une valeur" 1>&2; exit 4 ;;
    esac
done
if [ -z "$fichier" -o -z "$ligne" -o -z "$colonne" ]; then
    echo "usage : releve.sh -f <fichier> -l <ligne> -c <colonne> [-s <sep>] [-v]" 1>&2; exit 1
fi
if [ ! -f "$fichier" ]; then echo "releve.sh : fichier introuvable : $fichier" 1>&2; exit 1; fi
if [ "$(wc -l < "$fichier")" -lt "$ligne" ]; then echo "releve.sh : pas de ligne $ligne" 1>&2; exit 2; fi
contenu=$(head -n "$ligne" "$fichier" | tail -n 1)
if [ "$(echo "$contenu" | awk -F"$sep" '{ print NF }')" -lt "$colonne" ]; then
    echo "releve.sh : pas de champ $colonne" 1>&2; exit 3
fi
[ "$verbeux" = 1 ] && echo "[DEBUG] ligne $ligne, champ $colonne" 1>&2
echo "$contenu" | cut -d"$sep" -f"$colonne"
