# Niveau 7.3 : site apache désactivé et configuration fautive.
c="${MB_BALISE##*-}"
mb_rep "$MB_FOYER/service"
mb_poser "$MB_REP/fichiers/NOTE" "$MB_FOYER/service/NOTE"
if ! command -v apache2 >/dev/null; then
    mb_erreur "7.3 : apache2 absent, niveau non préparé"
    return 0
fi
install -d -o root -g www-data -m 750 /var/www/previsions /srv/observatoire/publication_archives
printf '<html><body>\n<h1>Observatoire de Port-Brevelle : prevision de surcote</h1>\n<p>Publiee le 15 novembre 2026 a 01 h 30 : 5,32 m</p>\n<p>Premiere moitie de la balise : MB-7.3-%s</p>\n</body></html>\n' "${c:0:3}" > /var/www/previsions/index.html
echo "Seconde moitie de la balise : ${c:3:3}" > /srv/observatoire/publication_archives/scelle.txt
chown root:www-data /var/www/previsions/index.html /srv/observatoire/publication_archives/scelle.txt
chmod 640 /var/www/previsions/index.html /srv/observatoire/publication_archives/scelle.txt
echo "ServerName semaphore" > /etc/apache2/conf-available/nom-du-serveur.conf
a2enconf -q nom-du-serveur >/dev/null 2>&1 || true

# La configuration fautive est posée tant que le niveau n'est pas validé.
# Niveau validé mais configuration disparue (conteneur recréé) : on repose
# la version corrigée et on réactive le site, pour la suite du jeu.
conf=/etc/apache2/sites-available/previsions.conf
if mb_est_valide 7.3 && [ "${MB_FORCER:-0}" != 1 ]; then
    if [ ! -f "$conf" ]; then
        sed 's|DocumentRoot /var/www/prevision$|DocumentRoot /var/www/previsions|; s|publication_archive"|publication_archives"|' \
            "$MB_REP/fichiers/previsions.conf" > "$conf"
        chown root:astreinte "$conf"; chmod 664 "$conf"
        a2dissite -q 000-default >/dev/null 2>&1 || true
        a2ensite -q previsions >/dev/null 2>&1 || true
        update-rc.d apache2 enable >/dev/null 2>&1 || true
    fi
elif [ ! -f "$conf" ] || [ "${MB_FORCER:-0}" = 1 ]; then
    install -o root -g astreinte -m 664 "$MB_REP/fichiers/previsions.conf" "$conf"
    a2dissite -q 000-default previsions >/dev/null 2>&1 || true
    service apache2 stop >/dev/null 2>&1 || true
    update-rc.d apache2 disable >/dev/null 2>&1 || true
fi
