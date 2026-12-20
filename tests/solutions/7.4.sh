# Solution de référence du niveau 7.4
cd ~/horloge || exit 1
ligne=$(grep 'rejeu --source' crontab_ltm.saisie)
set -f; set -- $ligne; set +f
printf 'rejeu=%02d:%02d\n' "$2" "$1" > reponses.txt
for n in $(atq 2>/dev/null | cut -f1); do atrm "$n"; done
cat > sauvegarde.sh <<'FIN'
#! /bin/bash
# sauvegarde.sh : archive les pièces du dossier, une archive par jour
cible="$HOME/horloge/sauvegardes/pieces-$(date +%F).tar.gz"
mkdir -p "$HOME/horloge/sauvegardes"
tar -czf "$cible" -C "$HOME/horloge" pieces || exit 1
echo "sauvegarde faite : $cible"
FIN
chmod 750 sauvegarde.sh
echo "30 2 * * * $HOME/horloge/sauvegarde.sh" | crontab - 2>/dev/null
verifier_etape 7.4
