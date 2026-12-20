# Niveau 7.2 : archives emboîtées (tar.gz > tar.bz2 > zip > uuencode > compress).
AR=/srv/observatoire/archives
install -d -m 755 "$AR"
c="${MB_BALISE##*-}"
t=$(mktemp -d)
(
    cd "$t" || exit 1
    # Tout au fond : les mesures, compressées (compress si disponible, sinon gzip)
    { echo "MESURES BRUTES — nuit du 14 au 15 novembre 2026"
      for i in $(seq 1 40); do echo "MG-0412-NO;2026-11-14;23h$((i % 60));$((600 + i % 30));987;125;B"; done
      echo "Première moitié de la balise : MB-7.2-${c:0:3}"; } > mesures.txt
    if command -v compress >/dev/null; then compress -f mesures.txt; m=mesures.txt.Z; else gzip -f mesures.txt; m=mesures.txt.gz; fi
    # ... encodées en texte, comme une pièce jointe d'autrefois
    if command -v uuencode >/dev/null; then uuencode "$m" "$m" > courrier.uu; rm -f "$m"; m=courrier.uu; fi
    # L'image disque de la clé
    mkdir contenu; echo "Seconde moitié de la balise : ${c:3:3}" > contenu/scelle.txt
    truncate -s 2M cle.img; mkfs.ext2 -q -F -d contenu cle.img >/dev/null 2>&1
    zip -q lot.zip "$m" cle.img
    echo "Bordereau : un lot zippé, saisi sur le poste du directeur." > bordereau.txt
    mkdir pieces; tar -cjf pieces/lot.tar.bz2 bordereau.txt lot.zip
    echo "Archive constituée par S. Kerbrat, 15 novembre, 01 h 10." > LISEZ-MOI.txt
    for i in 1 2 3; do head -c 3000 /dev/urandom | od -c > "leurre_$i.log"; done
    tar -czf nuit_du_14.tar.gz LISEZ-MOI.txt leurre_1.log leurre_2.log leurre_3.log pieces
)
install -m 644 "$t/nuit_du_14.tar.gz" "$AR/nuit_du_14.tar.gz"
find "$t" -delete
mb_rep "$MB_FOYER/archives"
mb_poser "$MB_REP/fichiers/NOTE" "$MB_FOYER/archives/NOTE"
