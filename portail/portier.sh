#!/bin/bash
# Marée basse — portier du mode multijoueur.
# ttyd lance ce script pour chaque visiteur du terminal web. Il demande un
# pseudo, puis ouvre une session dans le serveur « semaphore » PERSONNEL de
# ce joueur : un conteneur et deux volumes par pseudo. Le visiteur n'obtient
# jamais de shell dans le portail lui-même.

set -u
IMAGE="${MB_IMAGE:-maree-basse:latest}"
MAX="${MB_JOUEURS_MAX:-30}"
CODE_ACCES="${MB_CODE_ACCES:-}"
MONTAGE="${MB_MONTAGE:-non}"
MEMOIRE="${MB_MEMOIRE:-384m}"
ETAT="${MB_PORTAIL_ETAT:-/etat}"
VERROUS="${MB_PORTAIL_VERROUS:-/run/portier}"
mkdir -p "$ETAT/codes" "$VERROUS"
chmod 700 "$ETAT/codes"

trap '' INT QUIT TSTP
dire() { printf '%s\n' "$*"; }
empreinte() { printf '%s' "$1" | sha256sum | cut -d' ' -f1; }
quitter() { dire ""; dire "$1"; sleep 2; exit 1; }

dire ""
dire "  Observatoire des marées de Port-Brévelle"
dire "  Accès au serveur « semaphore » — chaque enquêteur a le sien."
dire ""

# 1. Code d'accès commun (facultatif, fixé par MB_CODE_ACCES)
if [ -n "$CODE_ACCES" ]; then
    essais=0
    while :; do
        read -r -s -t 120 -p "  Code d'accès : " saisie || quitter "Délai dépassé."
        dire ""
        [ "$saisie" = "$CODE_ACCES" ] && break
        essais=$((essais + 1))
        [ "$essais" -ge 3 ] && quitter "Code d'accès refusé."
        dire "  Ce n'est pas le bon code."
    done
fi

# 2. Pseudo : il nomme le conteneur et les volumes, d'où un format strict
essais=0
while :; do
    read -r -t 120 -p "  Ton pseudo (3 à 16 caractères : lettres minuscules et chiffres) : " pseudo ||
        quitter "Délai dépassé."
    [[ "$pseudo" =~ ^[a-z][a-z0-9]{2,15}$ ]] && break
    essais=$((essais + 1))
    [ "$essais" -ge 3 ] && quitter "Pseudo invalide."
    dire "  Pseudo refusé : commence par une lettre, puis lettres minuscules ou chiffres."
done

# 3. Code personnel : choisi à la première visite, demandé aux suivantes
fiche="$ETAT/codes/$pseudo"
if [ -f "$fiche" ]; then
    essais=0
    while :; do
        read -r -s -t 120 -p "  Ton code personnel : " code || quitter "Délai dépassé."
        dire ""
        [ "$(empreinte "$pseudo:$code")" = "$(cat "$fiche")" ] && break
        essais=$((essais + 1))
        [ "$essais" -ge 3 ] && quitter "Code personnel refusé pour « $pseudo »."
        dire "  Ce n'est pas le code de « $pseudo »."
    done
else
    dire "  Première visite de « $pseudo ». Choisis un code personnel : il te"
    dire "  sera redemandé pour reprendre ta partie. Note-le."
    while :; do
        read -r -s -t 120 -p "  Code personnel (4 caractères au moins) : " code || quitter "Délai dépassé."
        dire ""
        [ "${#code}" -ge 4 ] || { dire "  Trop court."; continue; }
        read -r -s -t 120 -p "  Encore une fois : " code2 || quitter "Délai dépassé."
        dire ""
        [ "$code" = "$code2" ] && break
        dire "  Les deux saisies diffèrent."
    done
    nb=$(docker ps -aq --filter "label=maree-basse.joueur" | wc -l)
    [ "$nb" -lt "$MAX" ] || quitter "Le serveur est complet ($MAX enquêteurs). Préviens ton encadrant."
    (umask 077; empreinte "$pseudo:$code" > "$fiche")
fi

nom="mb-joueur-$pseudo"

# 4. Conteneur personnel : créé à la première visite, recréé si l'image du
#    jeu a changé (la progression est dans les volumes, elle est conservée)
image_actuelle=$(docker image inspect -f '{{.Id}}' "$IMAGE" 2>/dev/null) ||
    quitter "L'image du jeu ($IMAGE) est introuvable. Préviens ton encadrant."
if docker container inspect "$nom" >/dev/null 2>&1; then
    if [ "$(docker container inspect -f '{{.Image}}' "$nom")" != "$image_actuelle" ] &&
       [ "$(docker container inspect -f '{{.State.Running}}' "$nom")" != "true" ]; then
        dire "  Le jeu a été mis à jour : ton serveur est reconstruit, ta progression est gardée."
        docker rm "$nom" >/dev/null
    fi
fi
if ! docker container inspect "$nom" >/dev/null 2>&1; then
    options=()
    if [ "$MONTAGE" = "oui" ]; then
        options+=(--cap-add SYS_ADMIN --security-opt apparmor:unconfined
                  --device-cgroup-rule "b 7:* rmw" --device /dev/loop-control)
    fi
    docker volume create --label "maree-basse.joueur=$pseudo" "mb-etat-$pseudo" >/dev/null
    docker volume create --label "maree-basse.joueur=$pseudo" "mb-foyers-$pseudo" >/dev/null
    docker create --name "$nom" --hostname semaphore --init \
        --label "maree-basse.joueur=$pseudo" \
        --network none --memory "$MEMOIRE" --pids-limit 400 \
        -e MB_SANS_TTYD=1 \
        -v "mb-etat-$pseudo:/var/lib/maree-basse" -v "mb-foyers-$pseudo:/home" \
        "${options[@]}" "$IMAGE" >/dev/null ||
        quitter "Création de ton serveur impossible. Préviens ton encadrant."
fi

# 5. Démarrage, puis attente de la fin de la préparation des niveaux
verrou="$VERROUS/$pseudo.$$"
: > "$verrou"
fermer() {
    rm -f "$verrou"
    # Dernière session de ce joueur : on arrête son serveur pour libérer la machine
    if ! ls "$VERROUS/$pseudo".* >/dev/null 2>&1; then
        docker stop -t 5 "$nom" >/dev/null 2>&1 &
    fi
}
trap fermer EXIT
trap 'exit 0' HUP TERM

docker start "$nom" >/dev/null || quitter "Démarrage de ton serveur impossible."
printf '  Démarrage de ton serveur'
pret=non
for _ in $(seq 1 180); do
    if docker exec "$nom" test -f /run/maree-basse/pret 2>/dev/null; then pret=oui; break; fi
    printf '.'
    sleep 1
done
dire ""
[ "$pret" = "oui" ] || quitter "Ton serveur ne répond pas. Réessaie dans un instant."

dire ""
dire "  Premier compte : stagiaire      mot de passe : premierquart"
dire ""

# 6. Session : l'invite de connexion du serveur du joueur
docker exec -it -e TERM="${TERM:-xterm-256color}" "$nom" login
dire ""
dire "  Session terminée. Ta progression est enregistrée sous le pseudo « $pseudo »."
sleep 2
