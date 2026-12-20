# Solution de référence du niveau 5.4
PATH=$PATH:/usr/sbin:/sbin      # outils d'administration, hors du PATH d'un simple utilisateur
mkdir -p ~/coffre && cd ~/coffre || exit 1
truncate -s 8M coffre.img echange.img
mkfs.ext2 -q -F -j coffre.img
if command -v mkfs.vfat >/dev/null; then mkfs.vfat echange.img >/dev/null; fi
{
    echo "bloc=$(dumpe2fs -h coffre.img 2>/dev/null | sed -n 's/^Block size: *//p')"
    echo "inode=$(dumpe2fs -h coffre.img 2>/dev/null | sed -n 's/^Inode size: *//p')"
} > reponses.txt
echo "$HOME/coffre/coffre.img /mnt/coffre ext3 loop,noauto 0 0" > fstab.ligne
verifier_etape 5.4
