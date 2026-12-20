# Niveau 4.6 : pièce versée, droits du dépôt, puis essais réels depuis deux comptes.
mb_inspecter() {
    local d=/srv/depot mode
    mode=$(stat -c %a "$d" 2>/dev/null); mode="0${mode:-0}"
    mb_constat "point 2 : /srv/depot/releve_brut.copie contient le relevé brut (scellé compris)" \
        grep -q "BRUT-$(mb_hex 10 4.6:scelle)" "$d/releve_brut.copie"
    mb_constat "point 3 : /srv/depot appartient au groupe cellule" \
        test "$(stat -c %G "$d" 2>/dev/null)" = "cellule"
    mb_constat "point 3 : propriétaire et groupe ont tous les droits, les autres aucun" \
        test $(( mode & 0777 )) -eq $(( 0770 ))
    mb_constat "point 3 : le bit sgid est posé sur le dépôt" test $(( mode & 02000 )) -ne 0
    mb_constat "point 3 : le sticky bit est posé sur le dépôt" test $(( mode & 01000 )) -ne 0
    rm -f "$d/.essai_legiste"
    runuser -u legiste -- touch "$d/.essai_legiste" 2>/dev/null
    mb_constat "essai réel : un fichier créé par un membre reçoit le groupe cellule" \
        test "$(stat -c %G "$d/.essai_legiste" 2>/dev/null)" = "cellule"
    mb_constat "essai réel : un autre membre ne peut pas le supprimer" \
        sh -c 'test -e "$1" && ! runuser -u outilleur -- rm -f "$1" 2>/dev/null && test -e "$1"' sh "$d/.essai_legiste"
    rm -f "$d/.essai_legiste"
}
