# Niveau 3.1 : processus du décor (relancés s'ils ont disparu).
c="${MB_BALISE##*-}"
bash "$MB_REP/fichiers/lanceur.sh" "${c:0:3}" "${c:3:3}" \
    "$(mb_hex 3 3.1:a)" "$(mb_hex 3 3.1:b)" "$(mb_hex 3 3.1:c)" "$(mb_hex 3 3.1:d)"
mb_rep "$MB_FOYER/processus"
mb_poser "$MB_REP/fichiers/NOTE" "$MB_FOYER/processus/NOTE"
