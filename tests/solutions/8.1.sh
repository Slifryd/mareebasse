# Solution de référence du niveau 8.1
PATH=$PATH:/usr/sbin:/sbin
img=/srv/observatoire/scelles/cle_secours.img
cd ~/secours || exit 1
find extrait -delete 2>/dev/null; mkdir -p extrait && debugfs -R "rdump / extrait" $img >/dev/null 2>&1
{
    find extrait -type f ! -name '*.gz' -exec cat {} +
    find extrait -type f -name '*.gz' -exec zcat {} +
} | grep '^MG-' | cut -d';' -f1 | sort | uniq -c | sort -k1,1nr -k2,2 | awk '{ print $2, $1 }' > inventaire.txt
{
    echo "inodes=$(dumpe2fs -h $img 2>/dev/null | sed -n 's/^Inode count: *//p')"
    echo "fichiers=$(find extrait -type f | wc -l)"
} > reponses.txt
mkdir -p ~/coffre && truncate -s 8M ~/coffre/secours.img && mkfs.ext2 -q -F -j ~/coffre/secours.img
verifier_etape 8.1
