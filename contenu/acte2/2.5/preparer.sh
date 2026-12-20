# Niveau 2.5 : algorithme des droits, umask, chgrp, chown, vidage d'un fichier.
# Le journal à vider : fichier du joueur dans un répertoire qui n'est pas à lui.
install -d -o root -g root -m 755 /srv/observatoire/scelle
if [ ! -e /srv/observatoire/scelle/journal.log ] || [ "${MB_FORCER:-0}" = 1 ]; then
    for i in $(seq 1 400); do
        echo "2026-11-14 23:$((i % 60)):00 rejeu: trame injectée pour MG-0412-NO"
    done > /srv/observatoire/scelle/journal.log
    chown quart:quart /srv/observatoire/scelle/journal.log
    chmod 640 /srv/observatoire/scelle/journal.log
fi

dossier="$MB_FOYER/paradoxe"
if mb_comme_compte test -d "$dossier" && [ "${MB_FORCER:-0}" != 1 ]; then
    return 0
fi
mb_comme_compte bash -s -- "$dossier" <<'FIN'
dossier="$1"
rm -rf "$dossier"; mkdir -p "$dossier"; chmod 750 "$dossier"; cd "$dossier" || exit 1
umask 077
echo "Pli confidentiel de la permanence : rendez-vous au phare à la basse mer." > pli.txt
chgrp cellule pli.txt; chmod 040 pli.txt
echo "Note de travail de la cellule." > note_cellule.txt
echo "Pièce n°7 : relevé manuscrit du 14 novembre." > piece_a_ceder.txt
chmod 640 piece_a_ceder.txt
FIN
mb_poser "$MB_REP/fichiers/NOTE" "$dossier/NOTE"
