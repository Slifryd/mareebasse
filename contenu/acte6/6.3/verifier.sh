# Niveau 6.3 : une arborescence de pièces de toutes natures est fabriquée
# pour l'essai ; les verdicts attendus sont écrits ici, un par pièce.
mb_essais() {
    local s="$MB_FOYER/outils/trier_piece.sh" d="$MB_E/dossier" x
    x=$(printf '%03x' $((RANDOM % 4096)))
    mkdir -p "$d/rep_$x" "$d/depot_$x"
    echo "donnees" > "$d/releve_$x.dat"; echo "notes" > "$d/notes_$x"
    : > "$d/vide_$x.txt"
    echo "prog" > "$d/outil_$x.sh"
    echo "s" > "$d/passe_$x"; echo "g" > "$d/groupe_$x"; echo "secret" > "$d/secret_$x.txt"
    ln -s "releve_$x.dat" "$d/raccourci_$x"; ln -s "nulle_part" "$d/casse_$x"
    {
        echo "$d/releve_$x.dat : ordinaire (.dat)"
        echo "$d/absent_$x : absent"
        echo "$d/rep_$x : repertoire"
        echo "$d/vide_$x.txt : vide"
        echo "$d/raccourci_$x : lien"
    } | mb_cas natures-simples 0 vide "\"$s\" \"$d/releve_$x.dat\" \"$d/absent_$x\" \"$d/rep_$x\" \"$d/vide_$x.txt\" \"$d/raccourci_$x\""
    {
        echo "$d/casse_$x : lien"
        echo "$d/depot_$x : collant"
        echo "$d/passe_$x : suid"
        echo "$d/groupe_$x : sgid"
        echo "$d/secret_$x.txt : illisible"
        echo "$d/outil_$x.sh : executable"
        echo "$d/notes_$x : ordinaire (sans extension)"
    } | mb_cas natures-speciales 0 vide "\"$s\" \"$d/casse_$x\" \"$d/depot_$x\" \"$d/passe_$x\" \"$d/groupe_$x\" \"$d/secret_$x.txt\" \"$d/outil_$x.sh\" \"$d/notes_$x\""
    : | mb_cas sans-argument 1 nonvide "\"$s\""
    printf '=== Tri des pièces ===\n1) trier un dossier\n2) afficher l'"'"'aide\nq) quitter\naide demandée\n' |
        mb_cas menu-choix-2 0 vide "echo 2 | \"$s\" --menu"
    printf '=== Tri des pièces ===\n1) trier un dossier\n2) afficher l'"'"'aide\nq) quitter\nau revoir\n' |
        mb_cas menu-choix-Q 0 vide "echo Q | \"$s\" --menu"
    printf '=== Tri des pièces ===\n1) trier un dossier\n2) afficher l'"'"'aide\nq) quitter\nchoix inconnu\n' |
        mb_cas menu-autre 0 vide "echo $x | \"$s\" --menu"
}
# Droits particuliers, posés après l'ouverture générale en lecture
mb_finir() {
    local d="$MB_E/dossier" f
    for f in "$d"/depot_*; do chmod 1755 "$f"; done
    for f in "$d"/outil_*; do chmod 755 "$f"; done
    for f in "$d"/passe_*; do chmod 4644 "$f"; done      # suid sans droit x : inoffensif
    for f in "$d"/groupe_*; do chmod 2644 "$f"; done
    for f in "$d"/secret_*; do chmod 600 "$f"; done
}
