# Solution de référence du niveau 4.3
r=$(grep -E '^[^:]*:[^:]*:[^:]*:([0-9]+):[^:]*:\1$' /srv/observatoire/telemetrie/comparaison.dat |
    cut -d: -f1 | sort | uniq -c | sort -n | tail -n 1)
valider 4.3 "$(echo $r | cut -d' ' -f2):$(echo $r | cut -d' ' -f1)"
