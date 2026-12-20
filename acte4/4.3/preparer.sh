# Niveau 4.3 : mesures rejouées à détecter par parenthèses capturantes.
T=/srv/observatoire/telemetrie
install -d -m 755 "$T"
g=$(mb_alea 4.3:graine 30000)
awk -v g="$g" 'BEGIN {
    srand(g); split("NO NE SE SO", s, " ")
    rej[1] = "MG-0412-NO"; rej[2] = "MG-0388-SE"; rej[3] = "MG-0455-SO"
    for (i = 1; i <= 6000; i++) {
        x = rand(); h = 400 + int(rand() * 300)
        if (x < 0.012)      { c = rej[1]; ref = h }
        else if (x < 0.019) { c = rej[2]; ref = h }
        else if (x < 0.024) { c = rej[3]; ref = h }
        else {
            c = sprintf("MG-%04d-%s", 100 + int(rand() * 500), s[int(rand() * 4) + 1])
            y = rand()
            if      (y < 0.05) ref = h "" int(rand() * 10)        # 53 contre 532
            else if (y < 0.10) ref = 1 "" h                        # 532 contre 1532
            else { ref = 400 + int(rand() * 300); if (ref == h) ref = h + 1 }
        }
        printf "%s:2026-11-14:%02dh%02d:%s:2026-10-31:%s\n", c, 18 + int(i / 1200), int(i / 20) % 60, h, ref
    }
}' > "$T/comparaison.dat"
chmod 644 "$T/comparaison.dat"
mb_attendu "$(grep -E '^[^:]*:[^:]*:[^:]*:([0-9]+):[^:]*:\1$' "$T/comparaison.dat" | cut -d: -f1 | sort | uniq -c | sort -n | tail -n 1 | awk '{ print $2 ":" $1 }')"
mb_rep "$MB_FOYER/telemetrie"
mb_poser "$MB_REP/fichiers/NOTE_3" "$MB_FOYER/telemetrie/NOTE_3"
