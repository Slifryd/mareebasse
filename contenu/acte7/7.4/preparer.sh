# Niveau 7.4 : crontab saisie, tâche at piégée, sauvegarde à planifier.
h="$MB_FOYER/horloge"
heure=$(( $(mb_alea 7.4:heure 5) + 20 )); minute=$(( $(mb_alea 7.4:minute 11) * 5 + 5 ))
if ! mb_comme_compte test -d "$h" || [ "${MB_FORCER:-0}" = 1 ]; then
    mb_comme_compte bash -s -- "$h" "$heure" "$minute" <<'FIN'
h="$1"; umask 027
mkdir -p "$h/pieces" "$h/sauvegardes"; cd "$h" || exit 1
echo "Pièce 1 : rapport d'incident de S. Kerbrat." > pieces/piece_1.txt
echo "Pièce 2 : relevé brut du 14 novembre." > pieces/piece_2.txt
echo "Pièce 3 : historique du compte ltm." > pieces/piece_3.txt
cat > crontab_ltm.saisie <<TABLE
# crontab de ltm — saisie par la cellule d'intervention
# m h  jour mois jsem  commande
*/10 * * * *     /usr/local/lib/observatoire/outils/verif_liaison >/dev/null 2>&1
$3 $2 * * *      /usr/local/lib/observatoire/processus/rejeu --source 2026-10-31
0 6 * * 1        /usr/local/lib/observatoire/outils/rapport_hebdo | mail -s rapport ltm
15 4 1 * *       find /var/log/observatoire -name '*.old' -mtime +30 -exec rm {} \;
TABLE
FIN
fi
# La tâche piégée est glissée une seule fois dans la file at du joueur
temoin="$MB_ETAT/pose-7.4-at"
if command -v at >/dev/null && ! mb_est_valide 7.4 && { [ ! -e "$temoin" ] || [ "${MB_FORCER:-0}" = 1 ]; }; then
    echo "rm -rf $h/pieces    # menage LTM" | runuser -u astreinte -- at 03:00 tomorrow >/dev/null 2>&1 || true
    : > "$temoin"
fi
mb_poser "$MB_REP/fichiers/NOTE" "$h/NOTE"
