#!/bin/bash
# releves : affiche les derniers relevés des marégraphes (voir man releves)
fichier=/srv/observatoire/releves/jour.dat
n=5
case "${1:-}" in
    --help)
        echo "Usage : releves [-n <nombre>] [--help]"
        echo "Affiche les dernières mesures reçues. Format des lignes : man 5 releves"
        exit 0 ;;
    -n) n="${2:-5}" ;;
    "") ;;
    *) echo "releves : option inconnue « $1 ». Essaie : releves --help" >&2; exit 2 ;;
esac
tail -n "$n" "$fichier"
