# Solution de référence du niveau 5.1
K=/srv/observatoire/classement
noms=$(find $K -samefile $K/piece_connue.txt -name 'fiche_*' | sed 's/.*fiche_//; s/\.txt//' | sort | tr -d '\n')
valider "MB-5.1-$noms"
