#!/bin/bash
# sceau : outil de la permanence. Ne répond que dans un environnement en ordre.
fragment() { echo '@BROUILLE@' | base64 -d | rev; }
if [ "${STATION:-}" != "semaphore" ]; then
    echo "sceau : je ne vois pas la variable STATION, ou elle ne vaut pas « semaphore »." >&2
    echo "        (Une variable non exportée reste dans ton shell : les programmes ne la voient pas.)" >&2
    exit 1
fi
echo "sceau : environnement conforme. yyy = $(fragment)"
