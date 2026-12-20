# Niveau 3.3 : gros fichiers de relevés et registre, régénérés à chaque démarrage.
J=/srv/observatoire/journaux
install -d -m 755 "$J"
c="${MB_BALISE##*-}"
ligne=$(( $(mb_alea 3.3:ligne 1500) + 1200 ))
rang=$(( $(mb_alea 3.3:rang 30) + 12 ))
g=$(mb_alea 3.3:graine 30000)

awk -v g="$g" -v k="$ligne" -v frag="${c:0:2}" 'BEGIN {
    srand(g); split("NO NE SE SO", s, " "); hex = "0123456789abcdef"
    for (i = 1; i <= 3000; i++) {
        ctrl = substr(hex, int(rand() * 16) + 1, 1) substr(hex, int(rand() * 16) + 1, 1)
        if (i == k) ctrl = frag
        printf "MG-%04d-%s:2026-11-14:%02d:%02d:%d:%d:%d:B:%s\n", 100 + int(rand() * 500), s[int(rand() * 4) + 1],
            18 + int(i / 600), int(i / 10) % 60, 480 + int(rand() * 160), 985 + int(rand() * 30), 110 + int(rand() * 20), ctrl
    }
}' > "$J/releves_14nov.dat"

{
    echo "nom:code:secteur:repere"
    awk -v g="$g" -v r="$rang" -v frag="${c:2:2}" 'BEGIN {
        srand(g + 1); split("NO NE SE SO", s, " "); hex = "0123456789abcdef"
        # la ligne de rang r, dans l ordre des codes croissants, porte le fragment
        for (o = 1; o <= 60; o++) {
            rep = substr(hex, int(rand() * 16) + 1, 1) substr(hex, int(rand() * 16) + 1, 1)
            if (o == r) rep = frag
            printf "Maregraphe-%02d:%d:%s:%s\n", int(rand() * 90) + 10, 100 + o * 7, s[int(rand() * 4) + 1], rep
        }
    }' | shuf
} > "$J/registre_maregraphes.txt"

commun="MG-0412-NO:${c:4:2}"
{ for i in $(seq 1 40); do echo "MG-0$((100 + i * 3))-SE:$(mb_hex 2 "3.3:p$i")"; done; echo "$commun"; } |
    sort -t: -k2 > "$J/liste_prestataire.txt"
{ for i in $(seq 1 40); do echo "MG-0$((101 + i * 3))-NE:$(mb_hex 2 "3.3:a$i")"; done; echo "$commun"; } |
    sort -t: -k2 -r > "$J/liste_alertes.txt"
chmod 644 "$J"/*

mb_rep "$MB_FOYER/journaux"
sed "s/@LIGNE@/$ligne/; s/@RANG@/$rang/" "$MB_REP/fichiers/NOTE" | mb_ecrire "$MB_FOYER/journaux/NOTE"
