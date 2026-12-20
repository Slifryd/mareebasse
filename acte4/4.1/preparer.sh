# Niveau 4.1 : journal de 50 000 lignes ; la réponse est calculée avec grep.
T=/srv/observatoire/telemetrie
install -d -m 755 "$T"
g=$(mb_alea 4.1:graine 30000)
awk -v g="$g" 'BEGIN {
    srand(g); split("NO NE SE SO", s, " "); split("rejeu Rejeu REJEU", r, " ")
    a = 5000 + int(rand() * 40000); b = 5000 + int(rand() * 40000)
    for (i = 1; i <= 50000; i++) {
        h = sprintf("2026-11-14 %02d:%02d:%02d", 18 + int(i / 9000), int(i / 150) % 60, i % 60)
        c = sprintf("MG-%04d-%s", 100 + int(rand() * 500), s[int(rand() * 4) + 1])
        x = rand()
        if (i == a)            print "ALERTE " h " " c " batterie sous le seuil"
        else if (i == b)       print h " " c " trame=OK marqueur [\\] niveau=" 480 + int(rand() * 160)
        else if (x < 0.0012)   print h " " c " trame=OK source=" r[int(rand() * 3) + 1] " niveau=" 480 + int(rand() * 160)
        else if (x < 0.004)    print h " " c " trame=KO fin d ALERTE transmise"
        else if (x < 0.006)    print h " " c " trame=perdue"
        else if (x < 0.008)    print h " " c " trame=OK suite ALERTE levee niveau=" 480 + int(rand() * 160)
        else                   print h " " c " trame=OK niveau=" 480 + int(rand() * 160)
    }
}' > "$T/telemetrie.log"
chmod 644 "$T/telemetrie.log"
n1=$(grep -ci 'rejeu' "$T/telemetrie.log")
n2=$(grep -n '^ALERTE' "$T/telemetrie.log" | cut -d: -f1)
n3=$(grep -vc 'trame=OK' "$T/telemetrie.log")
n4=$(grep -n '\[\\\]' "$T/telemetrie.log" | cut -d: -f1)
mb_attendu "$n1-$n2-$n3-$n4"
mb_rep "$MB_FOYER/telemetrie"
mb_poser "$MB_REP/fichiers/NOTE" "$MB_FOYER/telemetrie/NOTE"
