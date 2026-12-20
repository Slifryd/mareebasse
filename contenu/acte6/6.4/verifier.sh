# Niveau 6.4 : valeurs tirées au hasard ; le tirage est éprouvé sur 300 appels.
mb_essais() {
    local o="$MB_FOYER/outils" a b c s n min max attendu i
    a=$((RANDOM % 90 + 10)); b=$((RANDOM % 90 + 10)); c=$((RANDOM % 90 + 10))
    s=$((a + b + c))
    printf 'nombre : 3\nsomme : %s\nmoyenne : %s\n' "$s" "$(echo "scale=2; $s / 3" | bc)" |
        mb_cas moyenne 0 vide "\"$o/moyenne.sh\" $a $b $c"
    printf 'nombre : 2\nsomme : %s\nmoyenne : %s\n' "$((a + b))" "$(echo "scale=2; ($a + $b) / 2" | bc)" |
        mb_cas moyenne-verbeuse 0 nonvide "V=1 \"$o/moyenne.sh\" $a $b"
    : | mb_cas moyenne-sans-argument 1 nonvide "\"$o/moyenne.sh\""
    n=$((RANDOM % 6 + 4))
    { seq "$n" -1 1; echo partez; } | mb_cas decompte 0 vide "\"$o/decompte.sh\" $n"
    echo partez | mb_cas decompte-zero 0 vide "\"$o/decompte.sh\" 0"
    min=$((RANDOM % 20 + 3)); max=$((min + 3))
    attendu=$(seq "$min" "$max" | tr '\n' ' ')
    echo "$attendu" | mb_cas tirage-bornes-comprises 0 libre "for i in \$(seq 300); do \"$o/tirage.sh\" $min $max; done | sort -n | uniq | tr '\\n' ' '; echo"
    echo "$min" | mb_cas tirage-intervalle-d-un-seul 0 vide "\"$o/tirage.sh\" $min $min"
    : | mb_cas tirage-bornes-inversees 2 nonvide "\"$o/tirage.sh\" $max $min"
}
