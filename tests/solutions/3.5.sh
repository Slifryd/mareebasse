# Solution de référence du niveau 3.5 (les alias n'existent qu'en shell interactif)
xxx=$(/bin/cat ~/environnement/*.preuve | sed 's/.* = //')
PATH=$PATH:/usr/local/lib/observatoire/outils
export STATION=semaphore
yyy=$(sceau | sed 's/.* = //')
valider "MB-3.5-$xxx$yyy"
