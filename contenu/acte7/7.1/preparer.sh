# Niveau 7.1 : dépôt APT interne, paquet saisi, paquet intrus.
c="${MB_BALISE##*-}"
L=/usr/local/lib/maree-basse/paquets.sha256
if [ ! -f /srv/depot-apt/Packages ] || [ "${MB_FORCER:-0}" = 1 ]; then
    # shellcheck disable=SC1090,SC1091
    . "$MB_REP/fichiers/fabrique_paquets.sh"
    fabriquer_paquets "${c:0:3}" "${c:3:3}"
fi
# Empreintes des paquets que la garde de dpkg accepte d'installer
touch "$L"
for p in /srv/depot-apt/*.deb /srv/observatoire/scelles/paquets/*.deb; do
    e=$(sha256sum < "$p" | cut -d' ' -f1)
    grep -qx "$e" "$L" || echo "$e" >> "$L"
done
chmod 644 "$L"

# Dans le conteneur seulement : apt ne connaît plus que le dépôt interne
if [ -e /etc/maree-basse.conteneur ]; then
    for f in /etc/apt/sources.list /etc/apt/sources.list.d/*.sources /etc/apt/sources.list.d/*.list; do
        [ -e "$f" ] || continue
        case "$f" in */observatoire.list) continue ;; esac
        mv "$f" "$f.hors-service"
    done
    echo "deb [trusted=yes] file:/srv/depot-apt ./" > /etc/apt/sources.list.d/observatoire.list
fi
# Le paquet intrus est installé tant que le niveau n'est pas validé
if ! mb_est_valide 7.1 && ! dpkg -s rejeu-ltm >/dev/null 2>&1; then
    dpkg -i /srv/depot-apt/rejeu-ltm_0.9_all.deb >/dev/null 2>&1 || true
fi
mb_rep "$MB_FOYER/paquets"
mb_poser "$MB_REP/fichiers/NOTE" "$MB_FOYER/paquets/NOTE"
