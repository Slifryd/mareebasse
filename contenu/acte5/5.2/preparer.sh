# Niveau 5.2 : chaîne de liens symboliques dont un maillon est cassé.
# Le journal est dans un répertoire qu'on peut traverser mais pas lister.
R=/srv/observatoire/reserve
cache="$R/$(mb_hex 16 5.2:cache)"
install -d -m 711 "$R"; install -d -m 755 "$cache"
printf 'JOURNAL DE BORD — S. Kerbrat\n\n15 novembre, 00 h 50. Je copie les mesures brutes sur ma clé USB.\nSi on me cherche, qu on commence par elle.\n\nBalise : %s\n' "$MB_BALISE" > "$cache/journal_de_bord.txt"
chmod 644 "$cache/journal_de_bord.txt"

mb_rep "$MB_FOYER/surface"
fil="$MB_FOYER/surface/fil"
if ! mb_comme_compte test -d "$fil" || [ "${MB_FORCER:-0}" = 1 ]; then
    mb_comme_compte bash -s -- "$fil" "$cache/journal_de_bord.txt" <<'FIN'
mkdir -p "${1:?}"; cd "${1:?}" || exit 1
find . -mindepth 1 -delete
ln -s maillon_1 depart
ln -s maillon_2 maillon_1
ln -s maillon_3 maillon_2
ln -s maillon_quatre maillon_3
ln -s maillon_5 maillon_4
ln -s "$2" maillon_5
FIN
fi
mb_poser "$MB_REP/fichiers/NOTE_2" "$MB_FOYER/surface/NOTE_2"
