# Niveau 5.3 : images disque (table MBR, table GPT, partition ext2).
S=/srv/observatoire/scelles
install -d -m 755 "$S" /mnt/cle /mnt/coffre
nb_mbr=$(( $(mb_alea 5.3:mbr 3) + 2 ))      # 2 à 4 partitions
nb_gpt=$(( $(mb_alea 5.3:gpt 4) + 3 ))      # 3 à 6 partitions
scelle=$(mb_hex 6 5.3:scelle)
tmp=$(mktemp -d)

# Disque entier avec table MBR
if command -v sfdisk >/dev/null; then
    truncate -s 32M "$tmp/mbr.img"
    for i in $(seq 1 "$nb_mbr"); do echo ",6M,L"; done | sfdisk -q "$tmp/mbr.img" >/dev/null 2>&1
    install -m 644 "$tmp/mbr.img" "$S/cle_solenn.img"
else
    mb_erreur "5.3 : sfdisk absent, image MBR non créée"; nb_mbr=0
fi
# Second disque avec table GPT
if command -v sgdisk >/dev/null; then
    truncate -s 48M "$tmp/gpt.img"
    for i in $(seq 1 "$nb_gpt"); do sgdisk -n "$i:0:+4M" "$tmp/gpt.img" >/dev/null 2>&1; done
    install -m 644 "$tmp/gpt.img" "$S/disque_annexe.img"
else
    mb_erreur "5.3 : sgdisk absent, image GPT non créée"; nb_gpt=0
fi
# Première partition : système de fichiers ext2 contenant les pièces
mkdir "$tmp/contenu"
echo "$scelle" > "$tmp/contenu/scelle.txt"
printf 'MG-0412-NO;2026-11-14;23h10;612;987;125;B\nMG-0412-NO;2026-11-14;23h20;618;986;125;B\n' > "$tmp/contenu/mesures_brutes.csv"
echo "Copie faite le 15 novembre à 00 h 50. — S." > "$tmp/contenu/LISEZ-MOI"
truncate -s 4M "$tmp/p1.img"
mkfs.ext2 -q -F -d "$tmp/contenu" "$tmp/p1.img" >/dev/null 2>&1
install -m 644 "$tmp/p1.img" "$S/cle_solenn_partition1.img"
find "$tmp" -delete

mb_attendu "$nb_mbr-$nb_gpt-1,5-$scelle"

if [ "$(cat /run/maree-basse/montage 2>/dev/null)" = "oui" ]; then
    variante="  Les montages sont autorisés ici. sudo t'est ouvert pour monter une image
  en boucle sur /mnt/cle, et pour la démonter :
        sudo mount -o loop,ro <image> /mnt/cle
        sudo umount /mnt/cle"
else
    variante="  Ce serveur est une copie figée : les montages y sont interdits (sudo mount
  échouera). On lit donc les images sans les monter, avec debugfs :
        debugfs -R \"ls -l\" <image>
        debugfs -R \"cat /fichier\" <image>
  Observe tout de même les montages existants :  df -h ,  findmnt ,  cat /etc/mtab"
fi
mb_rep "$MB_FOYER/surface"
vf=$(mktemp); printf '%s\n' "$variante" > "$vf"
sed -e "/^@VARIANTE@\$/{r $vf" -e 'd}' "$MB_REP/fichiers/NOTE_3" |
    MB_FORCER=1 mb_ecrire "$MB_FOYER/surface/NOTE_3"
rm -f "$vf"
