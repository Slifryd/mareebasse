# Solution de référence du niveau 4.1
f=/srv/observatoire/telemetrie/telemetrie.log
valider 4.1 "$(grep -ci rejeu $f)-$(grep -n '^ALERTE' $f | cut -d: -f1)-$(grep -vc 'trame=OK' $f)-$(grep -n '\[\\\]' $f | cut -d: -f1)"
