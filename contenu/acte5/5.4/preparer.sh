# Niveau 5.4 : le joueur fabrique ses propres images.
install -d -m 755 /mnt/cle /mnt/coffre
if [ "$(cat /run/maree-basse/montage 2>/dev/null)" = "oui" ]; then
    variante="  6. Facultatif : monte ton coffre et dépose-y une pièce.
         sudo mount -o loop ~/coffre/coffre.img /mnt/coffre ; df -h /mnt/coffre
         sudo umount /mnt/coffre"
else
    variante="  (Sur ce serveur les montages sont interdits : le coffre restera fermé.)"
fi
mb_rep "$MB_FOYER/surface"
vf=$(mktemp); printf '%s\n' "$variante" > "$vf"
sed -e "/^@VARIANTE@\$/{r $vf" -e 'd}' "$MB_REP/fichiers/NOTE_4" |
    MB_FORCER=1 mb_ecrire "$MB_FOYER/surface/NOTE_4"
rm -f "$vf"
