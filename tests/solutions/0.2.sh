# Solution de référence du niveau 0.2
cat > ~/essai_radio/accuse.sh <<'FIN'
#! /bin/bash
if [ $# -eq 0 ]; then
    echo "usage : accuse.sh <indicatif>" 1>&2
    exit 1
fi
echo "Reçu, $1. Ici sémaphore."
FIN
chmod 750 ~/essai_radio/accuse.sh
verifier_etape 0.2
