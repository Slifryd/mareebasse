# Niveau 3.2 : trois sondes lancées par le joueur lui-même.
d="$MB_FOYER/sondes"
mb_rep "$d"
c="${MB_BALISE##*-}"
signaux=(10 12); noms=(USR1 USR2)
i=$(mb_alea 3.2:signal 2)
brouille() { printf '%s' "$1" | rev | base64; }

sonde() {  # sonde <lettre> <fragment> ; le corps est lu sur l'entrée standard
    local corps
    corps=$(cat)
    {
        sed -e "s/@NOM@/$1/g" -e "s|@BROUILLE@|$(brouille "$2")|" "$MB_REP/fichiers/sonde.modele" |
            grep -v '^@CORPS@$'
        printf '%s\n' "$corps"
    } | mb_ecrire "$d/sonde_$1" 750
}
sonde a "${c:0:2}" <<'FIN'
trap 'echo "sonde_a : reprise détectée. Fragment aa = $(fragment)"' CONT
while :; do sleep 1 & wait $!; done
FIN
sonde b "${c:2:2}" <<FIN
trap 'echo "sonde_b : signal attendu reçu. Fragment bb = \$(fragment)"' ${noms[$i]}
trap 'echo "sonde_b : ce n est pas le bon signal."' ${noms[$((1 - i))]} HUP
while :; do sleep 1 & wait \$!; done
FIN
sonde c "${c:4:2}" <<'FIN'
while :; do
    ni=$(ps -o ni= -p $$ | tr -d ' ')
    if [ "$ni" -ge 10 ]; then
        echo "sonde_c : gentillesse $ni, je peux parler. Fragment cc = $(fragment)"
        sleep 5
    else
        sleep 2
    fi
done
FIN
sed "s/@SIGNAL@/${signaux[$i]}/" "$MB_REP/fichiers/NOTE" | mb_ecrire "$d/NOTE"
