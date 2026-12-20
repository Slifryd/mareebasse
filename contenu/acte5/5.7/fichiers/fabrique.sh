# Niveau 5.7 : fabrique des pièces d'essai (HTML, configuration, paires).
#   fabrique <répertoire> <suffixe> <graine>
fabrique() {
    local d="$1" x="$2"
    RANDOM="$3"
    {
        echo '<table border="1">'
        printf '\t<tr><th>heure</th><th>hauteur</th><th>coefficient</th></tr>\n'
        local i n=$((6 + RANDOM % 5))
        for ((i = 0; i < n; i++)); do
            if [ $((RANDOM % 3)) -eq 0 ]; then printf '\t<tr style="color:red;">\n'; else printf '\t<tr>\n'; fi
            printf '\t\t<td>%02dh30</td><td>%d</td><td>%d</td>\n\t</tr>\n' "$i" $((450 + RANDOM % 120)) $((60 + RANDOM % 50))
        done
        echo '</table>'
    } > "$d/prevision$x.html"
    {
        echo "# configuration du rejeu"
        for ((i = 0; i < 5 + RANDOM % 6; i++)); do echo "param_$i = $((RANDOM % 900))"; done
        echo "# DEBUT OBSOLETE"
        for ((i = 0; i < 2 + RANDOM % 4; i++)); do echo "vieux_reglage_$i = $((RANDOM % 90))"; done
        echo "# FIN OBSOLETE"
        echo "seuil_alerte = 9999"
        echo "# DEBUT REJEU"
        for ((i = 0; i < 3 + RANDOM % 4; i++)); do echo "source_$i = /srv/observatoire/releves/2026-10-$((10 + RANDOM % 20)).dat"; done
        echo "plafond = 9999"
        echo "# FIN REJEU"
        echo "journal = /var/log/observatoire/rejeu.log"
    } > "$d/rejeu$x.conf"
    for ((i = 0; i < 4 + RANDOM % 5; i++)); do
        echo "capteur_$((RANDOM % 900))"; echo "$((400 + RANDOM % 300))"
    done > "$d/paires$x.txt"
}
