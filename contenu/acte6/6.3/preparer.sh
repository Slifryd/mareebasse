# Niveau 6.3 : tests, alternatives, document en ligne.
o="$MB_FOYER/outils"
mb_rep "$o"
printf '#! /bin/bash\n# trier_piece.sh <chemin>... | --menu : classe les pieces du dossier\n# (contenu effacé — à réécrire d après RECETTE_3)\n' | mb_ecrire "$o/trier_piece.sh" 640
mb_poser "$MB_REP/fichiers/RECETTE_3" "$o/RECETTE_3"
