# Solution de référence du niveau 4.2
T=/srv/observatoire/telemetrie
a=$(grep -Evc '^MG-[0-9]{4}-(NO|NE|SE|SO)$' $T/capteurs_declares.txt)
b=$(grep -Ev '^\s*(#|;|//|$)' $T/collecte.conf | wc -l)
c=$(cat -A $T/collecte.conf | grep '\^M\$$' | sed 's/^ *//; s/ =.*//')
valider 4.2 "$a-$b-$c"
