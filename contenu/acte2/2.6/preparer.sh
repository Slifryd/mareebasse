# Niveau 2.6 : comptes, groupes et trois répertoires partagés.
install -d -o quart -g quart -m 755 /srv/cellule

# Vieux compte à supprimer, tant que le niveau n'est pas validé
if ! mb_est_valide 2.6 || [ "${MB_FORCER:-0}" = 1 ]; then
    getent group fantomes >/dev/null || groupadd --gid 1251 fantomes
    getent passwd fantome >/dev/null ||
        useradd --uid 1250 --gid fantomes --no-create-home --home-dir /nonexistent \
            --shell /usr/sbin/nologin --comment "Ancien vacataire" fantome
fi
mb_rep "$MB_FOYER/cellule"
mb_poser "$MB_REP/fichiers/CAHIER_DES_CHARGES" "$MB_FOYER/cellule/CAHIER_DES_CHARGES"
