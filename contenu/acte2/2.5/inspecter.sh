# Niveau 2.5 : contrôle des modes, groupes et propriétaires (sous root).
mb_inspecter() {
    local d="$MB_FOYER/paradoxe"
    etat() { stat -c "$1" "$2" 2>/dev/null; }     # etat <format> <fichier>
    mb_constat "point 1 : pli.txt a les droits r--r----- (440) et reste au groupe cellule" \
        test "$(etat '%a %G' "$d/pli.txt")" = "440 cellule"
    mb_constat "point 2 : masques/fiche_a a les droits rw-r----- (640)" \
        test "$(etat '%a %F' "$d/masques/fiche_a")" = "640 regular empty file" -o "$(etat '%a %F' "$d/masques/fiche_a")" = "640 regular file"
    mb_constat "point 2 : masques/rep_a a les droits rwxr-x--- (750)" \
        test "$(etat '%a %F' "$d/masques/rep_a")" = "750 directory"
    mb_constat "point 2 : masques/fiche_b a les droits rw------- (600)" \
        test "$(etat %a "$d/masques/fiche_b")" = "600"
    mb_constat "point 2 : masques/reponse.txt donne le bon masque" \
        sh -c 'v=$(tr -d "[:space:]" < "$1" 2>/dev/null); test "$v" = 007 -o "$v" = 0007' sh "$d/masques/reponse.txt"
    mb_constat "point 3 : note_cellule.txt est au groupe cellule avec les droits rw-rw---- (660)" \
        test "$(etat '%a %G' "$d/note_cellule.txt")" = "660 cellule"
    mb_constat "point 4 : piece_a_ceder.txt appartient maintenant à veille" \
        test "$(etat %U "$d/piece_a_ceder.txt")" = "veille"
    mb_constat "point 5 : /srv/observatoire/scelle/journal.log existe toujours et il est vide" \
        test -f /srv/observatoire/scelle/journal.log -a ! -s /srv/observatoire/scelle/journal.log
}
