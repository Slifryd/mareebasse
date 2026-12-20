# Niveau 0.2 : contrôle de l'état réel du fichier (exécuté sous root).
mb_inspecter() {
    local f="$MB_FOYER/essai_radio/accuse.sh" mode
    if [ ! -f "$f" ] || [ -L "$f" ]; then
        mb_echec "accuse.sh est un fichier ordinaire de ~/essai_radio"
        return
    fi
    mb_ok "accuse.sh est un fichier ordinaire de ~/essai_radio"
    mode=$(stat -c %a "$f")
    mb_constat "accuse.sh t'appartient" test "$(stat -c %U "$f")" = "$MB_JOUEUR"
    mb_constat "accuse.sh est exécutable par son propriétaire (mode actuel : $mode)" \
        test $(( 0$mode & 0100 )) -ne 0
    mb_constat "ni le groupe ni les autres ne peuvent modifier accuse.sh (mode actuel : $mode)" \
        test $(( 0$mode & 0022 )) -eq 0
}
