# Niveau 3.4 : quatre pièces à reconstituer.
P=/srv/observatoire/pieces
rm -rf "$P"; install -d -m 755 "$P"
c="${MB_BALISE##*-}"
g=$(mb_alea 3.4:graine 30000)

# a) document découpé en morceaux de taille fixe (en octets : les lignes sont coupées)
{
    for i in $(seq 1 120); do
        echo "Ligne $i du bordereau de transmission — rien à signaler sur la voie $((i * 7 % 23))."
    done
    echo "Fin du bordereau. Fragment aa = ${c:0:2}"
} > "$P/.entier"
( cd "$P" && split -b 1200 .entier morceau_ && rm -f .entier )

# b) deux tableaux à rapprocher par leur code
cible=$(( $(mb_alea 3.4:cible 300) + 50 ))
awk -v g="$g" -v cible="$cible" -v frag="${c:2:2}" -v P="$P" 'BEGIN {
    srand(g); hex = "0123456789abcdef"
    split("Pointe,Anse,Phare,Balise,Jetee,Cale,Roche,Banc", t, ",")
    split("du Guet,de Kerlan,des Trepasses,du Minou,de Goulven,de Penhir,aux Moines,du Trevor", u, ",")
    for (i = 1; i <= 400; i++) {
        code = 1000 + i * 3
        nom = t[int(rand() * 8) + 1] " " u[int(rand() * 8) + 1] " " i
        ctrl = substr(hex, int(rand() * 16) + 1, 1) substr(hex, int(rand() * 16) + 1, 1)
        if (i == cible) { nom = "Phare de Roc'"'"'h Gwenn"; ctrl = frag }
        printf "%d:%s\n", code, nom > (P "/.stations")
        printf "%d:%d:%s\n", code, 400 + int(rand() * 300), ctrl > (P "/.mesures")
    }
}'
shuf "$P/.stations" > "$P/stations.txt"; shuf "$P/.mesures" > "$P/mesures.txt"
rm -f "$P/.stations" "$P/.mesures"

# c) configuration modifiée d'une seule ligne
for i in $(seq 1 180); do
    echo "parametre_$i = $(( (i * 37 + g) % 900 + 100 ))"
done > "$P/semaphore.conf.origine"
l=$(( $(mb_alea 3.4:conf 150) + 15 ))
sed "${l}s/.*/seuil_alerte_surcote = ${c:4:1}/" "$P/semaphore.conf.origine" > "$P/.o" && mv "$P/.o" "$P/semaphore.conf.origine"
sed "${l}s/.*/seuil_alerte_surcote = 9999/" "$P/semaphore.conf.origine" > "$P/semaphore.conf"

# d) note retournée, décalée de 13 lettres, avec fins de ligne Windows
cat <<FIN | tr 'A-Za-z' 'N-ZA-Mn-za-m' | rev | sed 's/$/\r/' > "$P/note_solenn.txt"
Si tu lis ceci, tu as su retourner, dechiffrer et nettoyer.
La configuration a ete modifiee ce soir, et pas par moi.
Dernier caractere de la balise, en toutes lettres : $(printf '%s' "${c:5:1}" | sed 's/0/zero/;s/1/un/;s/2/deux/;s/3/trois/;s/4/quatre/;s/5/cinq/;s/6/six/;s/7/sept/;s/8/huit/;s/9/neuf/;s/^a$/la lettre A/;s/^b$/la lettre B/;s/^c$/la lettre C/;s/^d$/la lettre D/;s/^e$/la lettre E/;s/^f$/la lettre F/')
Ecris-le comme dans les autres fragments : un chiffre, ou une lettre minuscule.
FIN
chmod 644 "$P"/*

mb_rep "$MB_FOYER/pieces"
mb_poser "$MB_REP/fichiers/NOTE" "$MB_FOYER/pieces/NOTE"
