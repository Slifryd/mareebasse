# Niveau 7.6 : librairies inspectées avec nm, file et ldd ; déchiffrement
# d'un message tiré au hasard, puis du dernier message de Solenn.
mb_essais() {
    local j="$MB_FOYER/julius" k maj=ABCDEFGHIJKLMNOPQRSTUVWXYZ min=abcdefghijklmnopqrstuvwxyz clair
    k=$((RANDOM % 20 + 3))
    clair="Essai du banc numero $RANDOM : la maree monte, le phare tient bon."
    printf '%s\n' "$clair" | tr 'A-Za-z' "${maj:k}${maj:0:k}${min:k}${min:0:k}" > "$MB_E/message.msg"
    echo 0 | mb_cas make 0 libre "make -C \"$j\" >/dev/null 2>&1; echo \$?"
    echo 1 | mb_cas librairie-statique 0 libre "nm \"$j/lib/libjulius.a\" 2>/dev/null | grep -c ' T julius_decale'"
    echo 1 | mb_cas librairie-dynamique 0 libre "file -L \"$j/lib/libjulius.so\" | grep -c 'shared object'"
    echo 1 | mb_cas programme-lie-dynamiquement 0 libre "ldd \"$j/bin/dechiffre\" | grep -c 'libjulius'"
    echo 0 | mb_cas programme-statique-autonome 1 libre "ldd \"$j/bin/dechiffre_statique\" 2>&1 | grep -c 'libjulius'"
    echo "$clair" | mb_cas dechiffrement-dynamique 0 vide "LD_LIBRARY_PATH=\"$j/lib\" \"$j/bin/dechiffre\" $k < \"$MB_E/message.msg\""
    echo "$clair" | mb_cas dechiffrement-statique 0 vide "\"$j/bin/dechiffre_statique\" $k < \"$MB_E/message.msg\""
    echo "Je suis au phare de Roc'h Gwenn. Solenn." |
        mb_cas dernier-message 0 vide "LD_LIBRARY_PATH=\"$j/lib\" \"$j/bin/dechiffre\" 14 < /srv/observatoire/dernier_quart.msg | tail -n 1"
}
