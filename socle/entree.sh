#!/bin/bash
# Marée basse — script d'entrée du conteneur « semaphore ».
# Prépare le jeu, démarre les services, puis attend.

set -u
ETAT=/var/lib/maree-basse
LIB=/usr/local/lib/maree-basse
journal() { echo "[semaphore] $*"; }

# 1. Volume d'état : droits et clés SSH conservées d'un démarrage à l'autre
install -d -o root -g root -m 755 "$ETAT"
install -d -o mbmoteur -g mbmoteur -m 700 "$ETAT/moteur"
install -d -o root -g root -m 700 "$ETAT/ssh"
for type in ed25519 rsa; do
    cle="$ETAT/ssh/ssh_host_${type}_key"
    [ -f "$cle" ] || ssh-keygen -q -t "$type" -N '' -f "$cle"
done
install -d -m 755 /run/sshd /run/maree-basse
rm -f /run/maree-basse/pret
# Sans réseau (mode multijoueur), le nom de la machine doit rester résoluble
# pour sudo et sshd.
getent hosts "$(hostname)" >/dev/null 2>&1 || echo "127.0.1.1 $(hostname)" >> /etc/hosts

# 2. Niveaux, mots de passe, fiches
if ! "$LIB/generer.sh"; then
    journal "ATTENTION : la génération des niveaux a signalé des erreurs."
fi

# 3. Les montages en boucle sont-ils possibles ? (niveaux 5.3, 5.4, 8.1)
montage=non
essai=$(mktemp -d)
if truncate -s 4M "$essai/img" && mkfs.ext2 -q "$essai/img" 2>/dev/null; then
    for n in 0 1 2 3 4 5 6 7; do
        [ -e "/dev/loop$n" ] || mknod "/dev/loop$n" b 7 "$n" 2>/dev/null
    done
    mkdir "$essai/mnt"
    if mount -o loop "$essai/img" "$essai/mnt" 2>/dev/null; then
        umount "$essai/mnt" && montage=oui
    fi
fi
rm -rf "$essai"
echo "$montage" > /run/maree-basse/montage
journal "montages en boucle : $montage"

# 4. Services
/usr/sbin/sshd
service cron start >/dev/null 2>&1 || journal "cron n'a pas démarré"
service atd start >/dev/null 2>&1 || journal "atd n'a pas démarré"
# Apache ne démarre que s'il est inscrit au niveau de démarrage 2 : il ne
# l'est pas au départ (niveau 7.3), et c'est update-rc.d qui l'y inscrit.
if ls /etc/rc2.d/S[0-9][0-9]apache2 >/dev/null 2>&1; then
    service apache2 start >/dev/null 2>&1 || journal "apache2 n'a pas démarré"
fi

# Terminal web : inutile en mode multijoueur, où le portail s'en charge
if [ -z "${MB_SANS_TTYD:-}" ]; then
    options_ttyd="-p 7681"
    ttyd --help 2>&1 | grep -q -- '--writable' && options_ttyd="$options_ttyd -W"
    # shellcheck disable=SC2086
    ttyd $options_ttyd -t titleFixed="Marée basse — sémaphore" login >/var/log/ttyd.log 2>&1 &
fi

# 5. Processus du décor fournis par les niveaux
for decor in /usr/local/share/maree-basse/contenu/*/*/decor.sh; do
    [ -f "$decor" ] && bash "$decor" &
done

: > /run/maree-basse/pret
journal "prêt. SSH : port 22 du conteneur ; terminal web : port 7681."
journal "premier compte : stagiaire / premierquart"

# 6. Attente ; arrêt propre sur SIGTERM
arreter() {
    journal "arrêt demandé."
    pkill -x ttyd 2>/dev/null
    service cron stop >/dev/null 2>&1
    service atd stop >/dev/null 2>&1
    service apache2 stop >/dev/null 2>&1
    pkill -x sshd 2>/dev/null
    exit 0
}
trap arreter TERM INT
while :; do
    sleep 3600 &
    wait $!
done
