# Niveau 6.5 : chaque fonction est appelée après chargement de la librairie.
# La sortie d'erreur est ramenée sur la sortie standard pour être comparée.
mb_essais() {
    local l="$MB_FOYER/outils/libtrace.sh" n f i mot
    mot="voie_$((RANDOM % 900 + 100))"
    echo "essai $mot" | mb_cas echo2 0 libre "( . \"$l\"; echo2 essai $mot ) 2>&1 >/dev/null"
    echo "[LOG] releve $mot" | mb_cas log 0 libre "( . \"$l\"; log releve $mot ) 2>&1 >/dev/null"
    echo "[ERR] capteur $mot muet" | mb_cas err 0 libre "( . \"$l\"; err capteur $mot muet ) 2>&1 >/dev/null"
    echo "[WARN] batterie $mot" | mb_cas warn 0 libre "( . \"$l\"; warn batterie $mot ) 2>&1 >/dev/null"
    echo "[DEBUG] etape $mot" | mb_cas debug-actif 0 libre "( V=1; . \"$l\"; debug etape $mot ) 2>&1 >/dev/null"
    : | mb_cas debug-inactif 0 vide "( unset V; . \"$l\"; debug etape $mot )"
    echo "0 1 1" | mb_cas est-entier 0 libre "( . \"$l\"; est_entier $((RANDOM)); a=\$?; est_entier 4x2; b=\$?; est_entier -3; c=\$?; echo \$a \$b \$c )"
    n=$((RANDOM % 6 + 4)); f=1; for ((i = 2; i <= n; i++)); do f=$((f * i)); done
    echo "$f" | mb_cas "fact" 0 vide "( . \"$l\"; fact $n )"
    echo 1 | mb_cas fact-zero 0 vide "( . \"$l\"; fact 0 )"
    n=$((RANDOM % 80 + 20))
    echo "$((n * (n + 1) / 2))" | mb_cas somme-jusqua 0 vide "( . \"$l\"; somme_jusqua $n )"
    echo "7 9 marin" | mb_cas variables-preservees 0 libre "( . \"$l\"; i=7; n=9; s=marin; fact 5 >/dev/null; somme_jusqua 12 >/dev/null; echo \$i \$n \$s )"
}
