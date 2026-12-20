# Niveau 6.1 : le script est lancé des trois façons, depuis des répertoires différents.
mb_essais() {
    local o="$MB_FOYER/outils" s station noms n1 n2 n3
    s="$o/bonjour_quart.sh"
    station="semaphore-$(mb_hex 2 6.1:station)"
    noms=(Yann Maelle Gwen Loic Anna Erwan Nolwenn Tanguy)
    n1="${noms[RANDOM % 8]}"; n2="${noms[RANDOM % 8]}"; n3="${noms[RANDOM % 8]}"
    echo "#!/bin/bash" | mb_cas premiere-ligne 0 libre "head -n 1 \"$s\" | tr -d ' '"
    echo "executable" | mb_cas droit-x 0 libre "test -x \"$s\" && echo executable"
    echo "Bonjour, $n1 ! Station : $station. Mode : normal." | mb_cas appel-direct 0 vide "\"$s\" $n1"
    echo "Bonjour, $n2 ! Station : $station. Mode : nuit." | mb_cas variable-a-l-appel 0 vide "MODE=nuit \"$s\" $n2"
    echo "Bonjour, $n3 ! Station : $station. Mode : normal." | mb_cas par-l-interpreteur 0 vide "cd / && bash \"$s\" $n3"
    echo "Bonjour, $n1 ! Station : $station. Mode : tempete." | mb_cas par-le-PATH 0 vide "cd /tmp && export MODE=tempete && PATH=\"\$PATH:$o\" && bonjour_quart.sh $n1"
}
