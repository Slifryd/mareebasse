#! /bin/bash
# nieme_ltm.sh <n> <elements...> — version « rapide » du prestataire
# NE PAS UTILISER : eval exécute tout ce qu'on lui donne.
n=$1
shift
eval "echo \${$n}"
