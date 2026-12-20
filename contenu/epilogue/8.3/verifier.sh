# Niveau 8.3 : le relevé du joueur est comparé à celui du script de référence.
mb_essais() {
    local l="$MB_FOYER/lundi" e=/srv/observatoire/passation
    echo 0 | mb_cas execution 0 libre "cd / && rm -f $e/etat.txt; \"$l/releve.sh\" >/dev/null 2>&1; echo \$?"
    bash "$MB_REP/fichiers/reference/releve.sh" | mb_cas releve 0 libre "cat $e/etat.txt"
    echo r | mb_cas releve-lisible-par-tous 0 libre "stat -c %A $e/etat.txt | cut -c8"
    echo 0 | mb_cas relance 0 libre "\"$l/releve.sh\" >/dev/null 2>&1; echo \$?"
    echo oui | mb_cas mot-de-cinq-lignes 0 libre "test \$(grep -c . $e/LISEZ-MOI.txt) -ge 5 && echo oui"
    echo r | mb_cas mot-lisible-par-tous 0 libre "stat -c %A $e/LISEZ-MOI.txt | cut -c8"
}
