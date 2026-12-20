# Programme du décor « diagnostic » (niveau 2.3), exécuté sous le compte du
# moteur : le joueur ne peut pas en lire le source.
c="${MB_BALISE##*-}"
ordre=""
if [ ! -t 0 ]; then
    IFS= read -r -t 2 ordre || true
fi
alertes=(
    "ALERTE batterie faible sur MG-0388-SE"
    "ALERTE délai de réponse dépassé sur MG-0412-NO"
    "ALERTE horloge décalée sur MG-0127-NE"
    "ALERTE trame incomplète reçue de MG-0455-SO"
    "ALERTE capteur de pression muet sur MG-0301-NO"
)
awk -v moitie1="MB-2.3-${c:0:3}" -v a0="${alertes[0]}" -v a1="${alertes[1]}" \
    -v a2="${alertes[2]}" -v a3="${alertes[3]}" -v a4="${alertes[4]}" 'BEGIN {
    a[0] = a0; a[1] = a1; a[2] = a2; a[3] = a3; a[4] = a4
    for (i = 1; i <= 2000; i++) {
        printf "[diag %04d] capteur MG-%04d : liaison correcte, mesure reçue\n", i, (i * 37) % 600 + 100
        if (i % 61 == 0) print a[(i / 61) % 5] > "/dev/stderr"
        if (i == 1337) print "ALERTE scellé de diagnostic, première moitié : " moitie1 > "/dev/stderr"
    }
}'
echo "[diag fin] 2000 capteurs interrogés."
if [ "$ordre" = "MODE COMPLET" ]; then
    echo "[diag complet] seconde moitié du scellé : ${c:3:3}"
fi
