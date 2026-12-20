# Niveau 6.6 : outil à options (getopts).
o="$MB_FOYER/outils"
mb_rep "$o"
printf '#! /bin/bash\n# releve.sh -f <fichier> -l <ligne> -c <colonne> [-s <sep>] [-v]\n# (contenu effacé — à réécrire d après RECETTE_6)\n' | mb_ecrire "$o/releve.sh" 640
mb_poser "$MB_REP/fichiers/RECETTE_6" "$o/RECETTE_6"
