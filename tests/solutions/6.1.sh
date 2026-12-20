# Solution de référence du niveau 6.1
cat > ~/outils/bonjour_quart.sh <<'FIN'
#! /bin/bash
# bonjour_quart.sh <nom> : salue la relève
. "$HOME/outils/config_quart.sh"
echo "Bonjour, $1 ! Station : $STATION. Mode : ${MODE:-normal}."
FIN
chmod 750 ~/outils/bonjour_quart.sh
verifier_etape 6.1
