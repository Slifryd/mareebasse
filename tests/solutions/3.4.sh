# Solution de référence du niveau 3.4
P=/srv/observatoire/pieces; cd ~/pieces || exit 1
aa=$(cat $P/morceau_* | tail -n 1 | sed 's/.* = //')
sort -t: -k1,1 $P/stations.txt > s.tri; sort -t: -k1,1 $P/mesures.txt > m.tri
bb=$(join -t: s.tri m.tri | grep "Roc'h Gwenn" | cut -d: -f4)
c=$(diff $P/semaphore.conf.origine $P/semaphore.conf | sed -n 's/^< .* = //p')
mot=$(tr -d '\r' < $P/note_solenn.txt | rev | tr 'A-Za-z' 'N-ZA-Mn-za-m' | sed -n 's/.*toutes lettres : //p')
d=$(printf '%s' "$mot" | sed 's/la lettre //;s/zero/0/;s/un/1/;s/deux/2/;s/trois/3/;s/quatre/4/;s/cinq/5/;s/six/6/;s/sept/7/;s/huit/8/;s/neuf/9/' | tr 'A-F' 'a-f')
valider "MB-3.4-$aa$bb$c$d"
