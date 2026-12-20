# Niveau 7.7 : synthèse. Vraies mesures, dépôt public, rapport à joindre.
install -d -m 755 /srv/observatoire/mesures
install -d -o root -g cellule -m 2775 /srv/observatoire/depot_public
awk -v g="$(mb_alea 7.7:graine 30000)" 'BEGIN { srand(g)
    for (i = 1; i <= 400; i++) {
        c = (rand() < 0.4) ? "MG-0412-NO" : ((rand() < 0.5) ? "MG-0388-SE" : "MG-0455-SO")
        printf "%s;2026-11-14;%02dh%02d;%d;%d;125;B\n", c, 18 + int(rand() * 6), int(rand() * 6) * 10, 590 + int(rand() * 50), 975 + int(rand() * 15)
    } }' > /srv/observatoire/mesures/vraies_mesures.csv
chmod 644 /srv/observatoire/mesures/vraies_mesures.csv
d="$MB_FOYER/dossier"
mb_rep "$d"
printf 'RAPPORT DE LA CELLULE\nLes mesures transmises le 14 novembre au soir par trois marégraphes étaient\ndes mesures rejouées. Le modèle de surcote avait été recompilé avec un biais.\n' | mb_ecrire "$d/rapport.txt"
mb_poser "$MB_REP/fichiers/CAHIER" "$d/CAHIER"
