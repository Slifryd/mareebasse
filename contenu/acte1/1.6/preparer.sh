# Niveau 1.6 : rangement d'un dossier. Contrôlé par l'inspecteur.
noms=(tirages telecopies radio telex meteo capitainerie presse maintenance)
gros="${noms[$(mb_alea "1.6:gros" 8)]}"
lettres=(b c d e)
lettre="${lettres[$(mb_alea "1.6:cle" 4)]}"

# File d'attente du système : un sous-répertoire bien plus lourd que les autres
for n in "${noms[@]}"; do
    rep="/var/spool/observatoire/$n"
    [ -d "$rep" ] && continue
    install -d -m 755 "$rep"
    if [ "$n" = "$gros" ]; then
        head -c 3000000 /dev/zero > "$rep/en_attente.spl"
    else
        head -c $(( ($(mb_alea "1.6:taille:$n" 280) + 20) * 1000 )) /dev/zero > "$rep/en_attente.spl"
    fi
done

casier="$MB_FOYER/quart/casier"
mb_rep "$MB_FOYER/quart"
if mb_comme_compte test -d "$casier" && [ "${MB_FORCER:-0}" != 1 ]; then
    return 0
fi
marque=$(mb_hex 8 "1.6:rapport")

mb_comme_compte bash -s -- "$MB_FOYER/quart" "$marque" "$lettre" <<'FIN'
base="$1"; marque="$2"; lettre="$3"
umask 027
rm -rf "$base/casier" "$base/depot"
mkdir -p "$base/casier/vide" "$base/casier/a_detruire/vieux/plus_vieux" "$base/depot/2026/novembre"
cd "$base/casier" || exit 1
printf 'Rapport de quart — nuit du 14 au 15 novembre 2026\nRéférence : RAPPORT-%s\n\n18 h 40. Les mesures du marégraphe MG-0412-NO sont identiques à celles\ndu 31 octobre, à la minute près. Une mer ne se répète jamais comme ça.\n' "$marque" > brouillon.txt
echo "copie périmée" > a_detruire/ancien.txt
echo "copie périmée" > a_detruire/vieux/plus_vieux/tres_ancien.txt
printf 'Registre des ouvertures du casier\n2026-11-14 02:17 S. Kerbrat\n' > registre
touch -d '2026-11-14 02:17:00' registre
cat > dmesg_extrait.txt <<DMESG
[86412.104873] usb 2-1: new high-speed USB device number 5 using xhci_hcd
[86412.253110] usb-storage 2-1:1.0: USB Mass Storage device detected
[86413.270514] scsi 6:0:0:0: Direct-Access     Generic  Flash Disk       8.07 PQ: 0 ANSI: 4
[86413.271802] sd 6:0:0:0: [sd$lettre] 15633408 512-byte logical blocks: (8.00 GB/7.45 GiB)
[86413.272366] sd 6:0:0:0: [sd$lettre] Write Protect is off
[86413.290991]  sd$lettre: sd${lettre}1
[86413.293478] sd 6:0:0:0: [sd$lettre] Attached SCSI removable disk
DMESG
echo "MG-0412-NO:2026-11-14:18:40:532:1004:126:B" > "$base/depot/2026/novembre/releve_14.txt"
echo "MG-0412-NO:2026-11-15:01:30:611:0987:125:B" > "$base/depot/2026/novembre/releve_15.txt"
echo "Dépôt des relevés à verser au dossier." > "$base/depot/LISEZ-MOI"
FIN

mb_poser "$MB_REP/fichiers/PROCEDURE" "$casier/PROCEDURE"
