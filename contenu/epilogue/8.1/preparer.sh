# Niveau 8.1 : image de la clé de secours, avec fichiers cachés, compressés
# et aux fins de ligne Windows.
S=/srv/observatoire/scelles
install -d -m 755 "$S" /mnt/cle /mnt/coffre
tmp=$(mktemp -d); masque=$(umask); umask 022
c="$tmp/contenu"; mkdir -p "$c/mesures/nuit" "$c/mesures/anciens" "$c/.brouillon"
produire() {  # produire <clé> <nombre de lignes> <date>
    awk -v g="$(mb_alea "8.1:$1" 30000)" -v n="$2" -v d="$3" 'BEGIN { srand(g)
        split("MG-0412-NO MG-0388-SE MG-0455-SO MG-0501-NE MG-0297-SE", st, " ")
        print "# capteur;date;heure;hauteur;pression;batterie;qualite"
        for (i = 1; i <= n; i++) {
            k = 1 + int(rand() * rand() * 5)
            printf "%s;%s;%02dh%02d;%d;%d;125;B\n", st[k], d, int(rand() * 24), int(rand() * 6) * 10, 520 + int(rand() * 120), 975 + int(rand() * 20)
            if (i % 17 == 0) print ""
        } }'
}
produire a $(( 40 + $(mb_alea 8.1:na 30) )) 2026-11-13 > "$c/mesures/2026-11-13.csv"
produire b $(( 40 + $(mb_alea 8.1:nb 30) )) 2026-11-14 > "$c/mesures/2026-11-14.csv"
produire c $(( 20 + $(mb_alea 8.1:nc 20) )) 2026-11-15 | sed 's/$/\r/' > "$c/mesures/nuit/2026-11-15.csv"
produire d $(( 30 + $(mb_alea 8.1:nd 30) )) 2026-10-31 | gzip -n > "$c/mesures/anciens/2026-10-31.csv.gz"
produire e $(( 10 + $(mb_alea 8.1:ne 15) )) 2026-11-15 > "$c/.brouillon/releve_a_la_main.csv"
echo "Clé de secours de S. Kerbrat. Ne pas formater." > "$c/LISEZ-MOI"
printf 'echelle;heure;hauteur\nRG-1;02h40;641\n' > "$c/mesures/nuit/echelle_roch_gwenn.txt"
truncate -s 4M "$tmp/cle.img"
mkfs.ext2 -q -F -d "$c" "$tmp/cle.img" >/dev/null 2>&1
install -m 644 "$tmp/cle.img" "$S/cle_secours.img"
find "$tmp" -delete
umask "$masque"

if [ "$(cat /run/maree-basse/montage 2>/dev/null)" = "oui" ]; then
    variante="Les montages sont autorisés :  sudo mount -o loop,ro <image> /mnt/cle"
else
    variante="Les montages sont interdits sur ce serveur : on lit l'image avec debugfs."
fi
mb_rep "$MB_FOYER/secours"
sed "s|^@VARIANTE@\$|$variante|" "$MB_REP/fichiers/CAHIER" | MB_FORCER=1 mb_ecrire "$MB_FOYER/secours/CAHIER"
