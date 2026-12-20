# Solution de référence du niveau 5.5
f=/srv/observatoire/mesures/releves_novembre.csv
PATH=$PATH:/usr/local/lib/observatoire/outils
n1=$(awk -F';' '$1 == "MG-0412-NO" && $4 > 600' $f | wc -l)
n2=$(awk -F';' '$1 ~ /-SO$/ && $7 == "D" && $5 < 990 { print $3 }' $f | head -n 1)
n3=$(awk -F';' /$(jour_de_tempete)/' && $7 == "R"' $f | wc -l)
valider 5.5 "$n1-$n2-$n3"
