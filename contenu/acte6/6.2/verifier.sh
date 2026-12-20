# Niveau 6.2 : listes tirées au hasard, dont une de plus de neuf éléments.
mb_essais() {
    local s="$MB_FOYER/outils/nieme.sh" mots n
    mots=(amarre balise chenal digue ecluse fanal galet havre jetee mole ponton quai rade sonde vigie)
    n=$((RANDOM % 3 + 1))
    echo "${mots[n - 1]}" | mb_cas simple 0 vide "\"$s\" $n ${mots[*]:0:4}"
    n=$((RANDOM % 4 + 10))
    echo "${mots[n - 1]}" | mb_cas au-dela-de-neuf 0 vide "\"$s\" $n ${mots[*]}"
    echo "Jean Bart" | mb_cas element-avec-espace 0 vide "\"$s\" 2 Surcouf \"Jean Bart\" Duguay"
    echo "${mots[4]}" | mb_cas dernier 0 vide "\"$s\" 5 ${mots[*]:0:5}"
    : | mb_cas sans-argument 1 nonvide "\"$s\""
    : | mb_cas liste-trop-courte 2 nonvide "\"$s\" 6 ${mots[*]:0:3}"
    : | mb_cas n-seul 2 nonvide "\"$s\" 1"
    : | mb_cas n-pas-entier 3 nonvide "\"$s\" deux ${mots[*]:0:3}"
    : | mb_cas n-nul 3 nonvide "\"$s\" 0 ${mots[*]:0:3}"
}
