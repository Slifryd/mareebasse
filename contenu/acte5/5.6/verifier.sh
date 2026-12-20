# Niveau 5.6 : trois fichiers tirés au hasard, trois seuils ; la référence
# est exécutée par le moteur sur les mêmes fichiers.
mb_essais() {
    local prog="$MB_FOYER/chiffres/anomalies.awk" ref="$MB_REP/fichiers/reference.awk" i f seuil err
    fabriquer() {  # fabriquer <fichier> <lignes> <taux de lignes mal formées>
        awk -v g="$RANDOM" -v n="$2" -v t="$3" 'BEGIN {
            srand(g); split("NO NE SE SO", s, " ")
            for (i = 1; i <= n; i++) {
                c = sprintf("MG-%04d-%s", 100 + int(rand() * 500), s[int(rand() * 4) + 1])
                l = sprintf("%s;2026-11-%02d;%02dh%02d;%d;%d;%d;B", c, 1 + int(rand() * 28), int(rand() * 24), int(rand() * 6) * 10, 420 + int(rand() * 260), 975 + int(rand() * 45), 105 + int(rand() * 25))
                if (rand() < t) l = l ";champ_en_trop"
                else if (rand() < t) l = "ligne tronquee;2026-11-14"
                print l
            }
        }' > "$1"
    }
    i=0
    for seuil in 640 "" 675; do
        i=$((i + 1)); f="$MB_E/mesures_$i.csv"
        if [ "$i" -eq 2 ]; then fabriquer "$f" 60 0; err=vide; else fabriquer "$f" 80 0.06; err=nonvide; fi
        # s'assurer qu'un fichier « avec erreurs » en contient au moins une
        [ "$err" = nonvide ] && echo "ligne tronquee;2026-11-14" >> "$f"
        SEUIL="$seuil" awk -F';' -v nom="$JOUEUR" -f "$ref" "$f" 2>/dev/null |
            mb_cas "fichier-$i" 0 "$err" "SEUIL=$seuil awk -F';' -f \"$prog\" \"$f\""
    done
}
