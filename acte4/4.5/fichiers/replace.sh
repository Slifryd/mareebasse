#!/bin/bash
# replace <ancien> <nouveau> : remplace un texte par un autre dans l'entrée standard
if [ $# -ne 2 ]; then
    echo "usage : replace <ancien> <nouveau>   (lit l'entrée standard)" >&2
    exit 1
fi
ancien=$(printf '%s' "$1" | sed 's/[][\.*^$/]/\\&/g')
nouveau=$(printf '%s' "$2" | sed 's/[\&/]/\\&/g')
exec sed "s/$ancien/$nouveau/g"
