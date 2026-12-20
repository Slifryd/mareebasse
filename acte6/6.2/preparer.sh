# Niveau 6.2 : arguments, codes de retour, mise en garde sur eval.
o="$MB_FOYER/outils"
mb_rep "$o"; mb_rep "$o/abime"
mb_poser "$MB_REP/fichiers/nieme_ltm.sh" "$o/abime/nieme_ltm.sh" 750
printf '#! /bin/bash\n# nieme.sh <n> <element>... : affiche le n-ieme element\n# (contenu effacé — à réécrire d après RECETTE_2)\n' | mb_ecrire "$o/nieme.sh" 640
mb_poser "$MB_REP/fichiers/RECETTE_2" "$o/RECETTE_2"
