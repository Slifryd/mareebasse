# Niveau 7.4 : le script de sauvegarde est exécuté ; le reste est inspecté.
mb_essais() {
    local h="$MB_FOYER/horloge"
    echo 0 | mb_cas sauvegarde-reussit 0 libre "cd / && \"$h/sauvegarde.sh\" >/dev/null 2>&1; echo \$?"
    echo 3 | mb_cas archive-du-jour 0 libre "tar -tzf \"$h/sauvegardes/pieces-\$(date +%F).tar.gz\" | grep -c 'piece_[123]\\.txt'"
    echo 0 | mb_cas relance-possible 0 libre "\"$h/sauvegarde.sh\" >/dev/null 2>&1; echo \$?"
}
