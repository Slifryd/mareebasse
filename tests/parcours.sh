#!/bin/bash
# Marée basse — parcours automatique : joue chaque niveau avec sa solution de
# référence, sous le compte du niveau, puis contrôle qu'il est validé.
# À lancer sous root, dans le conteneur (voir « make test »).
#   parcours.sh [niveau...]     sans argument : tous les niveaux

set -u
ICI="$(cd "$(dirname "$0")" && pwd)"
# shellcheck disable=SC1091
. /usr/local/lib/maree-basse/lib/commun.sh
[ "$(id -u)" = 0 ] || mb_mourir "parcours.sh : à lancer sous root."

niveaux="$*"
[ -n "$niveaux" ] || niveaux=$(mb_lister_niveaux | cut -f1)
reussis=0; rates=0
for id in $niveaux; do
    rep=$(mb_rep_niveau "$id")
    [ -n "$rep" ] || { echo "[??]    $id : niveau inconnu"; rates=$((rates + 1)); continue; }
    solution="$ICI/solutions/$id.sh"
    [ -f "$solution" ] || { echo "[??]    $id : pas de solution de référence"; rates=$((rates + 1)); continue; }
    compte=$(mb_lire_conf "$rep/niveau.conf" MB_COMPTE)
    # MB_MDP : mot de passe du compte, pour les solutions qui emploient sudo
    sortie=$(runuser -l "$compte" -c "MB_MDP='$(mb_motdepasse "$compte")' bash /dev/stdin" < "$solution" 2>&1)
    if mb_est_valide "$id"; then
        echo "[OK]    $id  $(mb_lire_conf "$rep/niveau.conf" MB_TITRE)"
        reussis=$((reussis + 1))
    else
        echo "[ECHEC] $id  $(mb_lire_conf "$rep/niveau.conf" MB_TITRE)"
        printf '%s\n' "$sortie" | sed 's/^/        | /'
        rates=$((rates + 1))
    fi
done
echo
echo "Parcours : $reussis niveau(x) validé(s), $rates en échec."
[ "$rates" -eq 0 ]
