# Niveau 5.7 : chaque fichier de commandes est essayé sur deux jeux tirés au hasard.
mb_essais() {
    # shellcheck disable=SC1090,SC1091
    . "$MB_REP/fichiers/fabrique.sh"
    local a="$MB_FOYER/aplomb" r="$MB_REP/fichiers/reference" x
    for x in 1 2; do
        fabrique "$MB_E" "_$x" "$RANDOM"
        tr -d '\n\t' < "$MB_E/prevision_$x.html" | sed -E -f "$r/html2csv.sed" | grep -v '^$' |
            mb_cas "html2csv-$x" 0 vide "tr -d '\\n\\t' < \"$MB_E/prevision_$x.html\" | sed -E -f \"$a/html2csv.sed\" | grep -v '^\$'"
        sed -n -f "$r/bloc.sed" "$MB_E/rejeu_$x.conf" |
            mb_cas "bloc-$x" 0 vide "sed -n -f \"$a/bloc.sed\" \"$MB_E/rejeu_$x.conf\""
        sed -f "$r/menage.sed" "$MB_E/rejeu_$x.conf" |
            mb_cas "menage-$x" 0 vide "sed -f \"$a/menage.sed\" \"$MB_E/rejeu_$x.conf\""
        sed -f "$r/paires.sed" "$MB_E/paires_$x.txt" |
            mb_cas "paires-$x" 0 vide "sed -f \"$a/paires.sed\" \"$MB_E/paires_$x.txt\""
    done
}
