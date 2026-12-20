# Niveau 6.5 : librairie de fonctions.
o="$MB_FOYER/outils"
mb_rep "$o"
printf '# libtrace.sh — librairie de la permanence, à charger avec « source »\n# Fonctions : echo2 log err warn debug est_entier fact somme_jusqua\n# (contenu effacé — à réécrire d après RECETTE_5)\n' | mb_ecrire "$o/libtrace.sh" 640
mb_poser "$MB_REP/fichiers/RECETTE_5" "$o/RECETTE_5"
