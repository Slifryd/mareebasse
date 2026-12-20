# Niveau 2.1 : fabrique, à partir de rapport.src, le rapport propre, le
# rapport abîmé et le paragraphe manquant. Chargé par preparer.sh et verifier.sh.
REPERE="[INSERER ICI LE CONTENU DE paragraphe_manquant.txt, PUIS SUPPRIMER CETTE LIGNE]"

rapport_propre() {
    grep -v '^#PARA-' "$1" | sed 's/^#DOUBLE //; s/^#SIGNATURE //'
}
paragraphe_manquant() {
    sed -n '/^#PARA-DEBUT/,/^#PARA-FIN/p' "$1" | grep -v '^#PARA-'
}
rapport_abime() {
    sed -n 's/^#SIGNATURE //p' "$1"
    awk -v repere="$REPERE" '
        /^#SIGNATURE /  { next }
        /^#PARA-DEBUT/  { print repere; saute = 1; next }
        /^#PARA-FIN/    { saute = 0; next }
        saute           { next }
        /^#DOUBLE /     { sub(/^#DOUBLE /, ""); print; print; next }
                        { print }
    ' "$1" | sed 's/tempête/tempette/g'
}
