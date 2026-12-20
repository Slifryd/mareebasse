# Niveau 6.1 : premier script, configuration chargée par source.
o="$MB_FOYER/outils"
mb_rep "$o"
printf '# Configuration de la permanence — chargée par les outils avec « source »\nSTATION="semaphore-%s"\n' "$(mb_hex 2 6.1:station)" |
    mb_ecrire "$o/config_quart.sh" 640
printf '#! /bin/bash\n# bonjour_quart.sh <nom> : salue la relève\n# (contenu effacé — à réécrire d après RECETTE_1)\n' | mb_ecrire "$o/bonjour_quart.sh" 640
mb_poser "$MB_REP/fichiers/RECETTE_1" "$o/RECETTE_1"
