# Niveau 5.4 : les images du joueur sont examinées sous SON compte (on ne
# fait jamais lire à root un système de fichiers fabriqué par un joueur).
mb_inspecter() {
    local d="$MB_FOYER/coffre" bloc inode
    j() { runuser -u "$MB_JOUEUR" -- "$@"; }
    mb_constat "point 1 : coffre.img est un système de fichiers ext avec journal" \
        j sh -c 'dumpe2fs -h "$1" 2>/dev/null | grep -q "has_journal"' sh "$d/coffre.img"
    mb_constat "point 3 : coffre.img passe le contrôle de fsck sans erreur" \
        j e2fsck -n -f "$d/coffre.img"
    if command -v dosfsck >/dev/null; then
        mb_constat "point 2 : echange.img est un système de fichiers FAT valide" \
            j dosfsck -n "$d/echange.img"
    else
        mb_constat "point 2 : echange.img est un système de fichiers FAT" \
            j sh -c 'file "$1" | grep -qi "FAT"' sh "$d/echange.img"
    fi
    bloc=$(j dumpe2fs -h "$d/coffre.img" 2>/dev/null | sed -n 's/^Block size: *//p')
    inode=$(j dumpe2fs -h "$d/coffre.img" 2>/dev/null | sed -n 's/^Inode size: *//p')
    mb_constat "point 4 : reponses.txt donne la bonne taille de bloc" \
        j grep -qx "bloc=${bloc:-introuvable}" "$d/reponses.txt"
    mb_constat "point 4 : reponses.txt donne la bonne taille d'inode" \
        j grep -qx "inode=${inode:-introuvable}" "$d/reponses.txt"
    mb_constat "point 5 : fstab.ligne a six colonnes : coffre.img, /mnt/coffre, ext3, loop et noauto, 0, 0" \
        j grep -Eq '^[^[:space:]]*coffre\.img[[:space:]]+/mnt/coffre[[:space:]]+ext3[[:space:]]+(loop,noauto|noauto,loop)[[:space:]]+0[[:space:]]+0[[:space:]]*$' "$d/fstab.ligne"
}
