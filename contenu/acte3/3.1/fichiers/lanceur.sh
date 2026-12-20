#!/bin/bash
# Lance les processus du décor du niveau 3.1 (exécuté sous root).
#   lanceur.sh <xxx> <yyy> <leurre1> <leurre2> <leurre3> <leurre4>
B=/usr/local/lib/observatoire/processus
pgrep -x rejeu >/dev/null && exit 0          # déjà lancés
rm -rf "$B"; install -d -m 755 "$B"
for nom in rejeu releve archivage veilleur guetteur; do ln -s /bin/sleep "$B/$nom"; done

pere() {  # pere <nom du père> <nom du fils> <compte>
    printf '#!/bin/bash\n%s infinity &\nwait\n' "$B/$2" > "$B/$1"
    chmod 755 "$B/$1"
    runuser -u "$3" -- setsid "$B/$1" >/dev/null 2>&1 < /dev/null &
}
pere "planif_$1" rejeu ltm
pere "planif_$3" releve imahe
pere "planif_$4" archivage avasseur

# Un père qui ne « ramasse » jamais son fils mort : le fils reste zombi
zombi() {  # zombi <programme> <canal> <avec zombi ? oui|non>
    local corps='exec -a "'"$1"' --canal='"$2"'" '"$B/$1"' infinity'
    [ "$3" = oui ] && corps='(exit 0) &
'"$corps"
    printf '#!/bin/bash\n%s\n' "$corps" > "$B/lance_$1_$2"
    chmod 755 "$B/lance_$1_$2"
    runuser -u imahe -- setsid "$B/lance_$1_$2" >/dev/null 2>&1 < /dev/null &
}
zombi veilleur "$2" oui
zombi veilleur "$5" non
zombi guetteur "$6" non
exit 0
