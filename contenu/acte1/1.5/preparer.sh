# Niveau 1.5 : une quarantaine d'entrées de types variés ; un seul tube
# nommé, un seul lien symbolique.
dossier="$MB_FOYER/quart/machines"
mb_rep "$MB_FOYER/quart"
if mb_comme_compte test -d "$dossier" && [ "${MB_FORCER:-0}" != 1 ]; then
    return 0
fi
c="${MB_BALISE##*-}"
graine_locale=$(mb_alea "1.5:machines" 32000)

mb_comme_compte bash -s -- "$dossier" "${c:0:3}" "${c:3:3}" "$graine_locale" <<'FIN'
dossier="$1"; debut="$2"; fin="$3"; RANDOM="$4"
rm -rf "$dossier"; mkdir -p "$dossier/.reserve"; chmod 750 "$dossier"; cd "$dossier" || exit 1
umask 027
hexa() { printf '%03x' $((RANDOM % 4096)); }
for ((n = 0; n < 18; n++)); do
    echo "canal de mesure, voie $n" > "canal_$(hexa)"
    echo "relais radio n°$n" > "relais_$(hexa)"
done
for d in baie_1 baie_2 baie_3; do mkdir "$d"; done
for ((n = 0; n < 6; n++)); do echo "réserve" > ".reserve/cible_$(hexa)"; done
echo "réserve" > ".reserve/cible_$fin"
rm -f "canal_$debut"; mkfifo "canal_$debut"
ln -s ".reserve/cible_$fin" "relais_$(hexa)"
FIN

mb_poser "$MB_REP/fichiers/inventaire.txt" "$dossier/inventaire.txt"
