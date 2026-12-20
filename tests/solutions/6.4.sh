# Solution de référence du niveau 6.4
cd ~/outils || exit 1
cat > moyenne.sh <<'FIN'
#! /bin/bash
if [ $# -eq 0 ]; then echo "usage : moyenne.sh <entier>..." 1>&2; exit 1; fi
somme=0
for x in "$@"; do
    [ "$V" = "1" ] && echo "j'ajoute $x" 1>&2
    somme=$(expr $somme + $x)
done
echo "nombre : $#"
echo "somme : $somme"
echo "moyenne : $(echo "scale=2; $somme / $#" | bc)"
FIN
cat > decompte.sh <<'FIN'
#! /bin/bash
n=$1
while [ $n -gt 0 ]; do
    echo $n
    n=$(expr $n - 1)
done
echo partez
FIN
cat > tirage.sh <<'FIN'
#! /bin/bash
min=$1; max=$2
if [ $min -gt $max ]; then echo "tirage.sh : min est plus grand que max" 1>&2; exit 2; fi
largeur=$(expr $max - $min + 1)
expr $min + $RANDOM % $largeur
exit 0
FIN
chmod 750 moyenne.sh decompte.sh tirage.sh
verifier_etape 6.4
