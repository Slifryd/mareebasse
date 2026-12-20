# Niveau 4.4 : arborescence de dépôts ; dates rafraîchies à chaque démarrage.
D=/srv/observatoire/depots
rm -rf "$D"; install -d -m 755 "$D"
c="${MB_BALISE##*-}"
RANDOM=$(mb_alea 4.4:graine 32000)
comptes=(ltm imahe avasseur skerbrat root)
secteurs=(nord sud est ouest large rade chenal estran)
for s in "${secteurs[@]}"; do
    for a in 2024 2025 2026; do
        rep="$D/$s/$a"; install -d -m 755 "$rep"
        for n in 1 2 3 4 5 6 7 8 9 10 11 12 13 14; do
            u="${comptes[RANDOM % 5]}"
            ext=(dat log conf txt); e="${ext[RANDOM % 4]}"
            f="$rep/releve_${s}_$n.$e"
            # taille : petite (moins de 20 Ko) ou grosse ; date : ancienne ou récente
            if [ $((RANDOM % 3)) -eq 0 ]; then taille=$((30000 + RANDOM)); else taille=$((500 + RANDOM % 9000)); fi
            { echo "leurre $(printf '%03x' $((RANDOM % 4096)))"; head -c "$taille" /dev/zero | tr '\0' '.'; echo; } > "$f"
            chown "$u" "$f"
            if [ $((RANDOM % 2)) -eq 0 ]; then touch -d "$((RANDOM % 300 + 30)) days ago" "$f"; else touch -d "$((RANDOM % 5 + 1)) days ago" "$f"; fi
            # aucun leurre ne réunit les cinq critères à la fois
            if [ "$u" = ltm ] && [ "$e" = dat ] && [ "$taille" -gt 20000 ]; then touch -d "90 days ago" "$f"; fi
        done
    done
done
# La cible
cible="$D/${secteurs[RANDOM % 8]}/2026/transfert_nocturne.dat"
{ echo "${c:0:3}"; head -c 40000 /dev/zero | tr '\0' '.'; echo; } > "$cible"
chown ltm "$cible"; touch -d "2 days ago" "$cible"
# Les trois fragments, dont un en majuscules
i=1
for nom in 1_voie.frag 2_voie.FRAG 3_voie.frag; do
    f="$D/${secteurs[RANDOM % 8]}/202$((4 + RANDOM % 3))/$nom"
    echo "${c:$((2 + i)):1}" > "$f"; chown ltm "$f"; i=$((i + 1))
done
for nom in 4_voie.frag 5_voie.FRAG; do          # leurres : pas à ltm
    f="$D/${secteurs[RANDOM % 8]}/2025/$nom"; echo "z" > "$f"; chown imahe "$f"
done
# Deux répertoires fermés, pour le bruit sur la sortie d'erreur
install -d -m 700 "$D/nord/scelles" "$D/large/prive"
chmod -R a+rX "$D"; chmod 700 "$D/nord/scelles" "$D/large/prive"

mb_rep "$MB_FOYER/battue"
mb_poser "$MB_REP/fichiers/NOTE" "$MB_FOYER/battue/NOTE"
