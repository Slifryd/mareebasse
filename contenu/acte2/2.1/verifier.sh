# Niveau 2.1 : contrôles ciblés, puis empreinte du texte complet. Le texte
# attendu n'est jamais affiché en entier.
mb_essais() {
    # shellcheck disable=SC1090,SC1091
    . "$MB_REP/fichiers/outil.sh"
    local f="$MB_FOYER/rapport/rapport_incident.txt" src="$MB_REP/fichiers/rapport.src"
    echo 0 | mb_cas doublons 0 libre "grep -v '^\$' \"$f\" | sort | uniq -d | wc -l"
    echo 0 | mb_cas fautes 1 libre "grep -c tempette \"$f\""
    echo 0 | mb_cas repere 1 libre "grep -c 'INSERER ICI' \"$f\""
    echo 1 | mb_cas paragraphe 0 libre "grep -c '^3\\. Accès' \"$f\""
    rapport_propre "$src" | tail -n 1 | mb_cas signature-en-dernier 0 libre "tail -n 1 \"$f\""
    rapport_propre "$src" | wc -l | mb_cas nombre-de-lignes 0 libre "wc -l < \"$f\""
    rapport_propre "$src" | sed 's/[[:space:]]*$//' | sha256sum |
        mb_cas texte-exact 0 libre "sed 's/[[:space:]]*\$//' \"$f\" | sha256sum"
    echo identique | mb_cas copie-emacs 0 libre "cmp -s \"$f\" \"$MB_FOYER/rapport/rapport_final.txt\" && echo identique"
    echo "Relu par quart" | mb_cas annotation-nano 0 libre "tail -n 1 \"$MB_FOYER/rapport/annotations.txt\""
}
