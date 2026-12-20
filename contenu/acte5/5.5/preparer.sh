# Niveau 5.5 : un mois de mesures ; la réponse est calculée avec awk.
M=/srv/observatoire/mesures
install -d -m 755 "$M" /usr/local/lib/observatoire/outils
printf '#!/bin/sh\n# jour_de_tempete : affiche la date de la tempête\necho 2026-11-14\n' |
    mb_ecrire_sys /usr/local/lib/observatoire/outils/jour_de_tempete 755
g=$(mb_alea 5.5:graine 30000)
awk -v g="$g" 'BEGIN {
    srand(g); split("NO NE SE SO", s, " "); split("B B B B B B D D R", q, " ")
    for (i = 1; i <= 20000; i++) {
        if (rand() < 0.04) c = "MG-0412-NO"
        else c = sprintf("MG-%04d-%s", 100 + int(rand() * 60) * 7, s[int(rand() * 4) + 1])
        printf "%s;2026-11-%02d;%02dh%02d;%d;%d;%d;%s\n", c, 1 + int(i / 667), int(rand() * 24), int(rand() * 6) * 10,
            420 + int(rand() * 260), 975 + int(rand() * 45), 105 + int(rand() * 25), q[int(rand() * 9) + 1]
    }
}' > "$M/releves_novembre.csv"
chmod 644 "$M/releves_novembre.csv"
n1=$(awk -F';' '$1 == "MG-0412-NO" && $4 > 600' "$M/releves_novembre.csv" | wc -l)
n2=$(awk -F';' '$1 ~ /-SO$/ && $7 == "D" && $5 < 990 { print $3; exit }' "$M/releves_novembre.csv")
n3=$(awk -F';' '$2 == "2026-11-14" && $7 == "R"' "$M/releves_novembre.csv" | wc -l)
mb_attendu "$n1-$n2-$n3"
mb_rep "$MB_FOYER/chiffres"
mb_poser "$MB_REP/fichiers/NOTE_5" "$MB_FOYER/chiffres/NOTE_5"
