# Niveau 7.4 : réponse sur la crontab saisie, file at, crontab du joueur.
mb_inspecter() {
    local h="$MB_FOYER/horloge" heure minute n piege=non
    heure=$(( $(mb_alea 7.4:heure 5) + 20 )); minute=$(( $(mb_alea 7.4:minute 11) * 5 + 5 ))
    mb_constat "point 1 : reponses.txt donne l'heure de la tâche de rejeu" \
        runuser -u "$MB_JOUEUR" -- grep -qx "rejeu=$(printf '%02d:%02d' "$heure" "$minute")" "$h/reponses.txt"
    if command -v atq >/dev/null; then
        for n in $(atq 2>/dev/null | awk -v u="$MB_JOUEUR" '$NF == u { print $1 }'); do
            at -c "$n" 2>/dev/null | grep -q 'horloge/pieces' && piege=oui
        done
        mb_constat "point 2 : la tâche d'effacement a été retirée de la file at" test "$piege" = non
    else
        mb_echec "point 2 : la commande at est absente de ce système"
    fi
    mb_constat "point 4 : la crontab lance sauvegarde.sh tous les jours à 2 h 30" \
        sh -c 'crontab -l -u "$1" 2>/dev/null | grep -Eq "^30[[:space:]]+0?2[[:space:]]+\*[[:space:]]+\*[[:space:]]+\*[[:space:]]+.*sauvegarde\.sh"' sh "$MB_JOUEUR"
}
