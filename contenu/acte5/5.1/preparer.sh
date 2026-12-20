# Niveau 5.1 : deux cents fiches identiques, dont deux liens physiques.
K=/srv/observatoire/classement
install -d -m 755 "$K"
find "$K" -mindepth 1 -delete
install -d -m 755 "$K/2024" "$K/2025" "$K/2026"
c="${MB_BALISE##*-}"
RANDOM=$(mb_alea 5.1:graine 32000)
a="${c:0:3}"; b="${c:3:3}"
# la balise liste les deux noms dans l'ordre alphabétique : on s'y conforme
if [[ "$a" > "$b" ]]; then t="$a"; a="$b"; b="$t"; mb_attendu "MB-5.1-$a$b"; fi
for i in $(seq 1 200); do
    nom=$(printf '%03x' $((RANDOM % 4096)))
    # aucune fiche ordinaire ne porte l'un des deux noms réservés
    [ "$nom" = "$a" ] || [ "$nom" = "$b" ] && continue
    echo "Fiche de classement de l'observatoire." > "$K/202$((4 + RANDOM % 3))/fiche_$nom.txt"
done
echo "Fiche de classement de l'observatoire." > "$K/piece_connue.txt"
ln "$K/piece_connue.txt" "$K/2024/fiche_$a.txt"
ln "$K/piece_connue.txt" "$K/2026/fiche_$b.txt"
chmod -R a+rX "$K"
mb_rep "$MB_FOYER/surface"
mb_poser "$MB_REP/fichiers/NOTE_1" "$MB_FOYER/surface/NOTE_1"
