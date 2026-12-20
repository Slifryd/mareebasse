# Niveau 8.2 : compilation contre la librairie du système, chiffrement comparé à tr.
mb_essais() {
    local d="$MB_FOYER/passation" k kp maj=ABCDEFGHIJKLMNOPQRSTUVWXYZ min=abcdefghijklmnopqrstuvwxyz clair
    # chiffrer, c'est avancer chaque lettre de k rangs
    kp=$(( $(mb_alea 8.2:decalage 9) + 3 ))
    k=$((RANDOM % 20 + 3))
    clair="Banc d'essai $RANDOM : la mer monte, le phare tient."
    printf '%s\n' "$clair" > "$MB_E/clair.txt"
    echo 2 | mb_cas paquets-installes 0 libre "dpkg -l libjulius libjulius-dev 2>/dev/null | grep -c '^ii'"
    echo 0 | mb_cas make 0 libre "make -C \"$d\" clean >/dev/null 2>&1; make -C \"$d\" >/dev/null 2>&1; echo \$?"
    echo 1 | mb_cas lie-a-la-librairie-du-systeme 0 libre "ldd \"$d/bin/chiffre\" | grep -Ec 'libjulius\\.so => /(usr/)?lib/libjulius\\.so'"
    printf '%s\n' "$clair" | tr 'A-Za-z' "${maj:k}${maj:0:k}${min:k}${min:0:k}" |
        mb_cas chiffrement 0 vide "\"$d/bin/chiffre\" $k < \"$MB_E/clair.txt\""
    echo 0 | mb_cas rien-a-refaire 0 libre "make -C \"$d\" -q; echo \$?"
    tr 'A-Za-z' "${maj:kp}${maj:0:kp}${min:kp}${min:0:kp}" < "$MB_REP/fichiers/consignes.txt" |
        mb_cas message-de-passation 0 libre "cat \"$d/message.chiffre\""
    echo 0 | mb_cas make-clean 0 libre "make -C \"$d\" clean >/dev/null 2>&1; ls \"$d/bin/chiffre\" \"$d\"/build/*.o 2>/dev/null | wc -l"
}
