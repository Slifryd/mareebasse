# Solution de référence du niveau 7.1
s() { echo "$MB_MDP" | sudo -k -S -p '' "$@"; }
if [ -e /etc/maree-basse.conteneur ]; then
    s apt-get update >/dev/null 2>&1
    apt-cache search trames >/dev/null
    s apt-get -y install lecteur-trames >/dev/null 2>&1
    s apt-get -y purge rejeu-ltm >/dev/null 2>&1
else        # hors conteneur : même résultat avec dpkg seul
    s dpkg -i /srv/depot-apt/lecteur-trames_1.0_all.deb >/dev/null 2>&1
    s dpkg -P rejeu-ltm >/dev/null 2>&1
fi
xxx=$(lecteur-trames | sed 's/.* = //')
s dpkg -i /srv/observatoire/scelles/paquets/sonde-maree_2.1_all.deb >/dev/null 2>&1
yyy=$(dpkg -L sonde-maree | sed -n 's/.*scelle_//p')
valider "MB-7.1-$xxx$yyy"
