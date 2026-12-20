# Niveau 5.7 : pièces à remettre en état avec sed.
P=/srv/observatoire/publication
install -d -m 755 "$P"
# shellcheck disable=SC1090,SC1091
. "$MB_REP/fichiers/fabrique.sh"
fabrique "$P" "" "$(mb_alea 5.7:graine 32000)"
chmod 644 "$P"/*
mb_rep "$MB_FOYER/aplomb"
mb_poser "$MB_REP/fichiers/NOTE_7" "$MB_FOYER/aplomb/NOTE_7"
