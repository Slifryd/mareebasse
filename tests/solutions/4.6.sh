# Solution de référence du niveau 4.6
prog=$(find / -type f -perm -4000 -user skerbrat 2> /dev/null | head -n 1)
"$prog" /srv/observatoire/brut/releve_brut.txt > /srv/depot/releve_brut.copie
chgrp cellule /srv/depot
chmod 3770 /srv/depot
verifier_etape 4.6
