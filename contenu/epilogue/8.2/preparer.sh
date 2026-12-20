# Niveau 8.2 : paquets de la librairie julius, sources de l'outil, consignes.
k=$(( $(mb_alea 8.2:decalage 9) + 3 ))        # 3 à 11
P=/srv/observatoire/passation/paquets
L=/usr/local/lib/maree-basse/paquets.sha256
if ! ls "$P"/libjulius_1.0_*.deb >/dev/null 2>&1 || [ "${MB_FORCER:-0}" = 1 ]; then
    # shellcheck disable=SC1090,SC1091
    . "$MB_REP/fichiers/fabrique_julius.sh"
    fabriquer_julius "$MB_REP/../../acte7/7.6/fichiers/src" "$k"
fi
touch "$L"
for p in "$P"/*.deb; do
    e=$(sha256sum < "$p" | cut -d' ' -f1)
    grep -qx "$e" "$L" || echo "$e" >> "$L"
done
chmod 644 "$L"
# Niveau déjà validé mais paquets disparus (conteneur recréé) : on les repose
if mb_est_valide 8.2 && ! dpkg -s libjulius-dev >/dev/null 2>&1; then
    dpkg -i "$P"/libjulius_1.0_*.deb "$P"/libjulius-dev_1.0_*.deb >/dev/null 2>&1 || true
fi
d="$MB_FOYER/passation"
mb_rep "$d"; mb_rep "$d/src"; mb_rep "$d/build"; mb_rep "$d/bin"
mb_poser "$MB_REP/fichiers/chiffre.c" "$d/src/chiffre.c"
mb_poser "$MB_REP/fichiers/consignes.txt" "$d/consignes.txt"
mb_poser "$MB_REP/fichiers/CAHIER" "$d/CAHIER"
