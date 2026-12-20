# Niveau 6.4 : nombres, boucles, hasard, mode verbeux.
o="$MB_FOYER/outils"
mb_rep "$o"
for nom in moyenne decompte tirage; do
    printf '#! /bin/bash\n# %s.sh — (contenu effacé — à réécrire d après RECETTE_4)\n' "$nom" | mb_ecrire "$o/$nom.sh" 640
done
mb_poser "$MB_REP/fichiers/RECETTE_4" "$o/RECETTE_4"
