# Niveau 4.2 : identifiants mal formés, configuration encombrée.
T=/srv/observatoire/telemetrie
install -d -m 755 "$T"
g=$(mb_alea 4.2:graine 30000)
awk -v g="$g" 'BEGIN {
    srand(g); split("NO NE SE SO", s, " ")
    for (i = 1; i <= 600; i++) {
        n = 100 + int(rand() * 9000); sec = s[int(rand() * 4) + 1]; x = rand()
        if      (x < 0.008) printf "mg-%04d-%s\n", n, sec
        else if (x < 0.016) printf "MG-%03d-%s\n", n % 1000, sec
        else if (x < 0.024) printf "MG-%04d-%s \n", n, sec
        else if (x < 0.032) printf "MG-%04d-XX\n", n
        else if (x < 0.040) printf "MG-%05d-%s\n", n * 7, sec
        else if (x < 0.046) printf "MG-%04d-%s\t\n", n, sec
        else if (x < 0.052) printf "MG_%04d_%s\n", n, sec
        else if (x < 0.058) printf " MG-%04d-%s\n", n, sec
        else                printf "MG-%04d-%s\n", n, sec
    }
}' > "$T/capteurs_declares.txt"

piege=$(( $(mb_alea 4.2:piege 30) + 5 ))
awk -v g="$g" -v piege="$piege" 'BEGIN {
    srand(g + 7); u = 0
    for (i = 1; i <= 220; i++) {
        x = rand()
        if      (x < 0.15) print ""
        else if (x < 0.22) print "   "
        else if (x < 0.27) print "\t\t"
        else if (x < 0.40) print "# reglage herite de l ancien serveur"
        else if (x < 0.47) print "  ; desactive par la permanence"
        else if (x < 0.53) print "\t// a revoir"
        else {
            u++
            ligne = sprintf("%sparam_%03d = %d", (rand() < 0.3 ? "  " : ""), i, int(rand() * 900))
            if (u == piege) ligne = ligne "\r"
            print ligne
        }
    }
}' > "$T/collecte.conf"
chmod 644 "$T/capteurs_declares.txt" "$T/collecte.conf"
a=$(grep -Evc '^MG-[0-9]{4}-(NO|NE|SE|SO)$' "$T/capteurs_declares.txt")
b=$(grep -Evc '^[[:space:]]*(#|;|//|$)' "$T/collecte.conf")
c=$(grep "$(printf '\r')\$" "$T/collecte.conf" | sed 's/^ *//; s/ =.*//')
mb_attendu "$a-$b-$c"
mb_rep "$MB_FOYER/telemetrie"
mb_poser "$MB_REP/fichiers/NOTE_2" "$MB_FOYER/telemetrie/NOTE_2"
