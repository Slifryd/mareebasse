# Niveau 4.5 : deux cents bordereaux, noms à espaces et apostrophes.
L=/srv/observatoire/lots
rm -rf "$L"; install -d -m 755 "$L"
install -d -m 755 /usr/local/lib/observatoire/outils
mb_ecrire_sys /usr/local/lib/observatoire/outils/replace 755 < "$MB_REP/fichiers/replace.sh"
RANDOM=$(mb_alea 4.5:graine 32000)
code=$(mb_hex 4 4.5:code)
noms=("bordereau" "bon de sortie" "fiche d'intervention" "relevé du soir" "note" "avis de passage")
cible=$((RANDOM % 150 + 20)); nb=0
for i in $(seq 1 200); do
    f="$L/${noms[RANDOM % 6]} $i.txt"
    [ $((RANDOM % 4)) -eq 0 ] && f="$L/bordereau_$i.txt"
    {
        echo "Bordereau n°$i — Observatoire de Port-Brévelle"
        case $((RANDOM % 5)) in
            0) echo "Objet : maintenance du capteur MG-0$((100 + RANDOM % 500))"; nb=$((nb + 1)) ;;
            1) echo "Objet : remplacement de batterie" ;;
            2) echo "Objet : contrôle de routine, rejeu des essais inactif" ;;
            *) echo "Objet : relève des données" ;;
        esac
        echo "Visa : la permanence"
    } > "$f"
    if [ "$i" -eq "$cible" ]; then
        f2="$L/fiche d'intervention de nuit $i.txt"; mv "$f" "$f2"
        echo "Mention : REJEU-ACTIF code=$code" >> "$f2"
    fi
done
chmod -R a+rX "$L"
mb_attendu "$code-$nb"
mb_rep "$MB_FOYER/lots"
mb_poser "$MB_REP/fichiers/NOTE" "$MB_FOYER/lots/NOTE"
