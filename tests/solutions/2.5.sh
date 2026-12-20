# Solution de référence du niveau 2.5
cd ~/paradoxe || exit 1
chmod u+r pli.txt
mkdir -p masques
( umask 027; touch masques/fiche_a; mkdir -p masques/rep_a )
( umask 077; touch masques/fiche_b )
echo 007 > masques/reponse.txt
chgrp cellule note_cellule.txt
chmod 660 note_cellule.txt
echo "$MB_MDP" | sudo -k -S -p '' chown veille piece_a_ceder.txt
> /srv/observatoire/scelle/journal.log
verifier_etape 2.5
