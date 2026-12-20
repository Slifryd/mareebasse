# Niveau 5.8 (facultatif) : classeur de théorie et trois calculs.
mb_ecrire_sys /usr/share/doc/observatoire/disques/classeur.txt < "$MB_REP/fichiers/disques/classeur.txt"
mb_rep "$MB_FOYER/surface"
mb_poser "$MB_REP/fichiers/CALCULS" "$MB_FOYER/surface/CALCULS"
mb_attendu "$(( 10 + 128 + 128 * 128 + 128 * 128 * 128 ))-$(( 12 + 256 + 256 * 256 + 256 * 256 * 256 ))-40"
