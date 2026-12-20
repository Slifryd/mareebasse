# Niveau 1.6 : contrôle du dossier rangé par le joueur (exécuté sous root ;
# les lectures dans le répertoire du joueur se font sous son propre compte).
mb_inspecter() {
    local c="$MB_FOYER/quart/casier" d noms gros lettres lettre marque
    d="$c/dossier"
    j() { runuser -u "$MB_JOUEUR" -- "$@"; }
    noms=(tirages telecopies radio telex meteo capitainerie presse maintenance)
    gros="${noms[$(mb_alea "1.6:gros" 8)]}"
    lettres=(b c d e)
    lettre="${lettres[$(mb_alea "1.6:cle" 4)]}"
    marque=$(mb_hex 8 "1.6:rapport")

    mb_constat "geste 1 : session.log existe et a été produit par la commande script" \
        j sh -c 'test -s "$1" && head -c 6 "$1" | grep -q "^Script"' sh "$c/session.log"
    mb_constat "geste 2 : dossier/pieces/2026/11/14 et dossier/pieces/2026/11/15 existent" \
        j test -d "$d/pieces/2026/11/14" -a -d "$d/pieces/2026/11/15"
    mb_constat "geste 3 : dossier/copie_depot contient tout le dépôt, et l'original est resté en place" \
        j test -f "$d/copie_depot/2026/novembre/releve_14.txt" -a -f "$d/copie_depot/2026/novembre/releve_15.txt" \
            -a -f "$d/copie_depot/LISEZ-MOI" -a -f "$MB_FOYER/quart/depot/2026/novembre/releve_14.txt"
    mb_constat "geste 4 : le brouillon est devenu dossier/pieces/2026/11/14/rapport.txt, et il n'y a plus de brouillon.txt" \
        j sh -c 'test ! -e "$1/brouillon.txt" && grep -q "RAPPORT-$3" "$2/pieces/2026/11/14/rapport.txt"' sh "$c" "$d" "$marque"
    mb_constat "geste 5 : les répertoires vide et a_detruire ont disparu" \
        j test ! -e "$c/vide" -a ! -e "$c/a_detruire"
    mb_constat "geste 6 : dossier/temoin existe et il est vide" \
        j test -f "$d/temoin" -a ! -s "$d/temoin"
    mb_constat "geste 6 : registre est daté d'aujourd'hui et son contenu est intact" \
        j sh -c 'test "$(date -r "$1" +%F)" = "$(date +%F)" && grep -q "S. Kerbrat" "$1"' sh "$c/registre"
    mb_constat "geste 7 : dossier/coupable.txt nomme le sous-répertoire le plus lourd de /var/spool/observatoire" \
        j sh -c 'test "$(basename "$(tr -d "[:space:]" < "$1")")" = "$2"' sh "$d/coupable.txt" "$gros"
    mb_constat "geste 8 : dossier/cle.txt donne le périphérique de la partition de la clé" \
        j sh -c 'test "$(tr -d "[:space:]" < "$1")" = "$2"' sh "$d/cle.txt" "/dev/sd${lettre}1"
}
