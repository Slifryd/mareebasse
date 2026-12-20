# Solution de référence du niveau 5.6 (jamais lisible par le joueur).
# Le nom de l'analyste est fourni par -v nom=... car elle tourne sous le
# compte du moteur.
BEGIN {
    print "RAPPORT D'ANOMALIES"
    print "analyste : " nom
    seuil = ENVIRON["SEUIL"]
    if (seuil == "") seuil = 600
    mesures = 0; anomalies = 0
}
NF != 7 {
    printf "ligne %d ignoree : %d champs\n", NR, NF > "/dev/stderr"
    next
}
{ mesures++ }
$4 + 0 > seuil + 0 {
    anomalies++
    printf "%d) ", NR
    for (i = 1; i <= NF; i++) printf "%s%s", $i, (i < NF ? " | " : "\n")
}
END {
    print "mesures : " mesures
    print "anomalies : " anomalies
    print "fichier : " FILENAME
}
