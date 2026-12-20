# Solution de référence du niveau 6.2
cat > ~/outils/nieme.sh <<'FIN'
#! /bin/bash
# nieme.sh <n> <element>... : affiche le n-ieme element
if [ $# -eq 0 ]; then
    echo "usage : nieme.sh <n> <element>..." 1>&2
    exit 1
fi
if ! echo "$1" | grep -Eq '^[1-9][0-9]*$'; then
    echo "nieme.sh : « $1 » n'est pas un entier strictement positif" 1>&2
    exit 3
fi
n=$1
shift
if [ $# -lt "$n" ]; then
    echo "nieme.sh : la liste ne compte que $# élément(s), il en faut $n" 1>&2
    exit 2
fi
echo "${!n}"
exit 0
FIN
chmod 750 ~/outils/nieme.sh
verifier_etape 6.2
