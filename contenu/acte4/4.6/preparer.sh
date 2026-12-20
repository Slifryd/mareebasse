# Niveau 4.6 : programme suid compilé sur place, relevé protégé, dépôt à régler.
O=/usr/local/lib/observatoire/outils
install -d -m 755 "$O" /usr/share/doc/observatoire /srv/observatoire/brut
install -m 644 "$MB_REP/fichiers/lire_releve.c" /usr/share/doc/observatoire/lire_releve.c
if [ ! -x "$O/lire_releve" ] || [ "${MB_FORCER:-0}" = 1 ]; then
    gcc -O2 -Wall -o "$O/lire_releve" "$MB_REP/fichiers/lire_releve.c"
fi
chown skerbrat:skerbrat "$O/lire_releve"; chmod 4755 "$O/lire_releve"

{
    echo "RELEVÉ BRUT — nuit du 14 au 15 novembre 2026 — copie de S. Kerbrat"
    echo "scellé : BRUT-$(mb_hex 10 4.6:scelle)"
    echo "MG-0412-NO : hauteur réelle lue sur l'échelle à 23 h 10 : 6,12 m"
    echo "MG-0412-NO : hauteur transmise par le capteur : 5,32 m"
} > /srv/observatoire/brut/releve_brut.txt
chown skerbrat:skerbrat /srv/observatoire/brut/releve_brut.txt; chmod 600 /srv/observatoire/brut/releve_brut.txt

if [ ! -d /srv/depot ] || [ "${MB_FORCER:-0}" = 1 ]; then
    rm -rf /srv/depot
    install -d -o analyste -g analyste -m 755 /srv/depot
fi
mb_rep "$MB_FOYER/passe-droit"
mb_poser "$MB_REP/fichiers/NOTE" "$MB_FOYER/passe-droit/NOTE"
