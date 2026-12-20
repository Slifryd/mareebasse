# Niveau 8.1 : l'inventaire de référence est recalculé à partir de l'image.
mb_essais() {
    local img=/srv/observatoire/scelles/cle_secours.img d="$MB_PRIVE/cle" s="$MB_FOYER/secours" k="$MB_FOYER/coffre/secours.img"
    PATH=$PATH:/usr/sbin:/sbin
    mkdir -p "$d"
    debugfs -R "rdump / $d" "$img" >/dev/null 2>&1
    ( cd "$d" || exit 1
      find . -type f ! -name '*.gz' -exec cat {} +
      find . -type f -name '*.gz' -exec zcat {} +
    ) | grep '^MG-' | cut -d';' -f1 | sort | uniq -c | sort -k1,1nr -k2,2 | awk '{ print $2, $1 }' |
        mb_cas inventaire 0 libre "cat \"$s/inventaire.txt\""
    echo "inodes=$(dumpe2fs -h "$img" 2>/dev/null | sed -n 's/^Inode count: *//p')" |
        mb_cas nombre-d-inodes 0 libre "grep '^inodes=' \"$s/reponses.txt\""
    echo "fichiers=$(cd "$d" && find . -type f | wc -l)" |
        mb_cas nombre-de-fichiers 0 libre "grep '^fichiers=' \"$s/reponses.txt\""
    echo 8388608 | mb_cas coffre-de-8-Mo 0 libre "stat -c %s \"$k\""
    echo 1 | mb_cas coffre-journalise 0 libre "PATH=\$PATH:/usr/sbin:/sbin; dumpe2fs -h \"$k\" 2>/dev/null | grep -c 'has_journal'"
    echo 0 | mb_cas coffre-sain 0 libre "PATH=\$PATH:/usr/sbin:/sbin; e2fsck -n -f \"$k\" >/dev/null 2>&1; echo \$?"
}
