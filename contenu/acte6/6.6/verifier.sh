# Niveau 6.6 : deux fichiers tirés au hasard (séparateurs : et ;), huit cas.
mb_essais() {
    local s="$MB_FOYER/outils/releve.sh" ref="$MB_REP/fichiers/reference/releve.sh" a="$MB_E/stations.txt" b="$MB_E/mesures.csv" i l c
    for i in $(seq 1 12); do echo "MG-0$((RANDOM % 900 + 100))-NO:Station $i:$((RANDOM % 300 + 400)):$(printf '%02x' $((RANDOM % 256)))"; done > "$a"
    for i in $(seq 1 9); do echo "capteur$i;2026-11-14;$((RANDOM % 24))h10;$((RANDOM % 300 + 400));B"; done > "$b"
    l=$((RANDOM % 12 + 1)); c=$((RANDOM % 4 + 1))
    bash "$ref" -f "$a" -l "$l" -c "$c" | mb_cas extraction 0 vide "\"$s\" -f \"$a\" -l $l -c $c"
    l=$((RANDOM % 9 + 1))
    bash "$ref" -f "$b" -l "$l" -c 4 -s ';' | mb_cas autre-separateur 0 vide "\"$s\" -s ';' -c 4 -l $l -f \"$b\""
    bash "$ref" -f "$a" -l 3 -c 2 | mb_cas verbeux 0 nonvide "\"$s\" -v -f \"$a\" -l 3 -c 2"
    : | mb_cas option-manquante 1 nonvide "\"$s\" -f \"$a\" -l 3"
    : | mb_cas fichier-absent 1 nonvide "\"$s\" -f \"$MB_E/absent.txt\" -l 1 -c 1"
    : | mb_cas ligne-absente 2 nonvide "\"$s\" -f \"$a\" -l 13 -c 1"
    : | mb_cas champ-absent 3 nonvide "\"$s\" -f \"$a\" -l 2 -c 5"
    : | mb_cas option-inconnue 4 nonvide "\"$s\" -z -f \"$a\" -l 2 -c 1"
    : | mb_cas valeur-manquante 4 nonvide "\"$s\" -f \"$a\" -c 1 -l"
}
