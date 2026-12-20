#!/bin/bash
# Garde de update-rc.d (niveaux 7.3 et 8.3).
# shellcheck disable=SC1091
. /usr/local/lib/maree-basse/gardes/_garde.sh
[ $# -eq 2 ] || garde_refuser "usage admis ici : sudo update-rc.d <service> {defaults|enable|disable|remove}"
garde_parmi "$1" apache2 cron atd || garde_refuser "service non admis ici : $1"
garde_parmi "$2" defaults enable disable remove || garde_refuser "action non admise : $2"
exec /usr/sbin/update-rc.d "$1" "$2"
