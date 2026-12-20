# Solution de référence du niveau 4.4
D=/srv/observatoire/depots; cd ~/battue || exit 1
xxx=$(find $D -type f -user ltm -name '*.dat' -size +20k -mtime -7 -exec head -n 1 {} \; 2> /dev/null)
find $D -type f -user ltm \( -name '*.frag' -o -name '*.FRAG' \) -exec cp {} . \; 2> /dev/null
yyy=$(cat 1_voie.* 2_voie.* 3_voie.* | tr -d '\n')
valider "MB-4.4-$xxx$yyy"
