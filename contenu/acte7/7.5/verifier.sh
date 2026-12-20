# Niveau 7.5 : le modèle sain est compilé par le moteur et sert de référence.
mb_essais() {
    local m="$MB_FOYER/modele" S="$MB_REP/fichiers/src" ref="$MB_PRIVE/houle_ref" f="$MB_E/mesures.csv" st
    gcc -Wall "$S/houle.c" "$S/calcul.c" "$S/trace.c" -o "$ref" || return 1
    st="MG-0$((RANDOM % 800 + 100))-SE"
    awk -v g="$RANDOM" -v st="$st" 'BEGIN { srand(g)
        for (i = 1; i <= 300; i++) {
            c = (rand() < 0.3) ? st : ((rand() < 0.5) ? "MG-0412-NO" : "MG-0388-SE")
            printf "%s;2026-11-14;%02dh%02d;%d;987;125;B\n", c, int(rand() * 24), int(rand() * 6) * 10, 520 + int(rand() * 160)
        } }' > "$f"
    echo 0 | mb_cas make 0 libre "make -C \"$m\" clean >/dev/null 2>&1; make -C \"$m\" >/dev/null 2>&1; echo \$?"
    "$ref" "$st" "$f" | mb_cas resultat-sans-biais 0 vide "\"$m/houle\" $st \"$f\""
    "$ref" "$f" | mb_cas station-par-defaut 0 vide "\"$m/houle\" \"$f\""
    : | mb_cas station-inconnue 2 nonvide "\"$m/houle\" MG-9999-XX \"$f\""
    echo 0 | mb_cas rien-a-refaire 0 libre "make -C \"$m\" -q; echo \$?"
    echo 0 | mb_cas recompilation-minimale 1 libre "sleep 1; touch \"$m/calcul.c\"; make -C \"$m\" 2>&1 | grep -c 'trace\\.c'"
    "$ref" "$st" "$f" | mb_cas make-debug 0 nonvide "make -C \"$m\" debug >/dev/null 2>&1; \"$m/houle_debug\" $st \"$f\""
    echo 0 | mb_cas make-clean 0 libre "make -C \"$m\" clean >/dev/null 2>&1; ls \"$m\"/*.o \"$m/houle\" \"$m/houle_debug\" 2>/dev/null | wc -l"
    echo 1 | mb_cas en-tete-protege 0 libre "grep -c '^#ifndef' \"$m/calcul.h\""
}
