# Niveau 1.2 : pages de manuel maison, documentation info, index absent.
for page in releves.1 releves.5 semaphore.8; do
    mb_ecrire_sys "/usr/local/share/man/man${page##*.}/$page" < "$MB_REP/fichiers/$page"
done
sed "s/@BALISE@/$MB_BALISE/" "$MB_REP/fichiers/semaphore.info" |
    mb_ecrire_sys /usr/local/share/info/semaphore.info
mb_ecrire_sys /usr/local/bin/releves 755 < "$MB_REP/fichiers/releves.sh"

# Quelques mesures pour que la commande releves ait quelque chose à montrer
{
    for minute in 00 10 20 30 40 50; do
        echo "MG-0412-NO:2026-11-16:07:$minute:$((480 + 10#$minute / 2)):1011:127:B"
        echo "MG-0388-SE:2026-11-16:07:$minute:$((471 + 10#$minute / 2)):1011:125:B"
    done
} | mb_ecrire_sys /srv/observatoire/releves/jour.dat

# L'index du manuel ne connaît pas ces pages tant que mandb n'a pas tourné.
# En cas de « carnet --rejouer », on l'efface pour retrouver l'état initial.
if [ "${MB_FORCER:-0}" = 1 ]; then
    rm -f /var/cache/man/local/index.db /var/cache/man/oldlocal/index.db
fi

mb_rep "$MB_FOYER/quart"
mb_rep "$MB_FOYER/quart/manuel"
mb_poser "$MB_REP/fichiers/NOTE" "$MB_FOYER/quart/manuel/NOTE"
