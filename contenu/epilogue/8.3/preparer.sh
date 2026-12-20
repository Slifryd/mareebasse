# Niveau 8.3 : répertoire publié, squelette du site, dossier de travail.
install -d -o root -g permanence -m 775 /srv/observatoire/passation
if command -v apache2 >/dev/null; then
    conf=/etc/apache2/sites-available/passation.conf
    if [ ! -f "$conf" ] || [ "${MB_FORCER:-0}" = 1 ]; then
        printf '# Site de passation : à écrire (niveau 8.3).\n# Il doit publier /srv/observatoire/passation à l adresse /passation\n' > "$conf"
        a2dissite -q passation >/dev/null 2>&1 || true
    fi
    chown root:permanence "$conf"; chmod 664 "$conf"
else
    mb_erreur "8.3 : apache2 absent, site non préparé"
fi
mb_rep "$MB_FOYER/lundi"
mb_poser "$MB_REP/fichiers/CAHIER" "$MB_FOYER/lundi/CAHIER"
