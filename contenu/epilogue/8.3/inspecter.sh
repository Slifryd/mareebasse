# Niveau 8.3 : site publié, inscription au démarrage, crontab et file at.
mb_inspecter() {
    local n tache=non
    mb_constat "point 3 : le site passation est activé" test -e /etc/apache2/sites-enabled/passation.conf
    if command -v curl >/dev/null && command -v apache2 >/dev/null; then
        mb_constat "point 3 : http://localhost/passation/etat.txt rend le relevé" \
            sh -c 'curl -fs http://localhost/passation/etat.txt | cmp -s - /srv/observatoire/passation/etat.txt'
        mb_constat "point 3 : http://localhost/passation/LISEZ-MOI.txt rend ton mot" \
            sh -c 'curl -fs http://localhost/passation/LISEZ-MOI.txt | cmp -s - /srv/observatoire/passation/LISEZ-MOI.txt'
    else
        mb_echec "point 3 : apache ou curl est absent de ce système"
    fi
    mb_constat "point 3 : apache est inscrit au démarrage (lien S dans /etc/rc2.d)" \
        sh -c 'ls /etc/rc2.d/S[0-9][0-9]apache2 >/dev/null 2>&1'
    mb_constat "point 4 : la crontab lance releve.sh chaque lundi à 7 heures" \
        sh -c 'crontab -l -u "$1" 2>/dev/null | grep -Eq "^0[[:space:]]+0?7[[:space:]]+\*[[:space:]]+\*[[:space:]]+(1|lun|mon)[[:space:]]+.*releve\.sh"' sh "$MB_JOUEUR"
    if command -v atq >/dev/null; then
        for n in $(atq 2>/dev/null | awk -v u="$MB_JOUEUR" '$NF == u { print $1 }'); do
            at -c "$n" 2>/dev/null | grep -q 'releve\.sh' && tache=oui
        done
    fi
    mb_constat "point 4 : une tâche at relancera releve.sh" test "$tache" = oui
}
