# Niveau 7.7 : le script est lancé ; ses produits sont comparés à ceux du modèle sain.
mb_essais() {
    local d="$MB_FOYER/dossier" S="$MB_REP/../7.5/fichiers/src" ref="$MB_PRIVE/houle_ref"
    gcc -Wall "$S/houle.c" "$S/calcul.c" "$S/trace.c" -o "$ref" || return 1
    echo 0 | mb_cas execution 0 libre "cd / && rm -f \"$d/prevision.txt\" \"$d/dossier.tar.gz\"; \"$d/instruire.sh\" >/dev/null 2>&1; echo \$?"
    "$ref" MG-0412-NO /srv/observatoire/mesures/vraies_mesures.csv | mb_cas prevision 0 libre "cat \"$d/prevision.txt\""
    echo "prevision.txt rapport.txt" | mb_cas archive 0 libre "tar -tzf \"$d/dossier.tar.gz\" | sed 's|.*/||' | grep -v '^\$' | sort | tr '\\n' ' '; echo"
    echo "depose" | mb_cas depot-public 0 libre "cmp -s \"$d/dossier.tar.gz\" /srv/observatoire/depot_public/dossier.tar.gz && echo depose"
    echo "journal" | mb_cas journal 0 libre "test \$(wc -l < \"$d/journal.log\") -ge 4 && echo journal"
    echo 0 | mb_cas relance 0 libre "\"$d/instruire.sh\" >/dev/null 2>&1; echo \$?"
}
