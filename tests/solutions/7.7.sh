# Solution de référence du niveau 7.7
cat > ~/dossier/instruire.sh <<'FIN'
#! /bin/bash
# instruire.sh : reconstitue le dossier d'instruction de bout en bout
d="$HOME/dossier"
noter() { echo "$(date '+%F %T') $*" >> "$d/journal.log"; }
make -C "$HOME/modele" > /dev/null 2>&1 || { echo "instruire.sh : compilation impossible" 1>&2; exit 1; }
noter "modele recompile"
"$HOME/modele/houle" MG-0412-NO /srv/observatoire/mesures/vraies_mesures.csv > "$d/prevision.txt" || exit 1
noter "prevision calculee : $(cat "$d/prevision.txt")"
tar -czf "$d/dossier.tar.gz" -C "$d" prevision.txt rapport.txt || exit 1
noter "archive fabriquee"
cp "$d/dossier.tar.gz" /srv/observatoire/depot_public/ || exit 1
noter "archive deposee au depot public"
exit 0
FIN
chmod 750 ~/dossier/instruire.sh
verifier_etape 7.7
