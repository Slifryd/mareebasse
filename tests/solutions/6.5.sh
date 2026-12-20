# Solution de référence du niveau 6.5
cat > ~/outils/libtrace.sh <<'FIN'
# libtrace.sh — librairie de la permanence
echo2() { echo "$*" 1>&2; }
log()   { echo2 "[LOG] $*"; }
err()   { echo2 "[ERR] $*"; }
warn()  { echo2 "[WARN] $*"; }
debug() { if [ "$V" = "1" ]; then echo2 "[DEBUG] $*"; fi; }
est_entier() { echo "$1" | grep -Eq '^[0-9]+$'; }
fact() {
    local n=$1
    if [ $n -le 1 ]; then echo 1; return 0; fi
    expr $n \* $(fact $(expr $n - 1))
}
somme_jusqua() {
    local n=$1 s=0 i
    for ((i = 1; i <= n; i++)); do s=$(expr $s + $i); done
    echo $s
}
FIN
verifier_etape 6.5
