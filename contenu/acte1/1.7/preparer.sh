# Niveau 1.7 (facultatif) : textes d'histoire et questionnaire.
for f in "$MB_REP"/fichiers/histoire/*.txt; do
    mb_ecrire_sys "/usr/share/doc/observatoire/histoire/$(basename "$f")" < "$f"
done
mb_rep "$MB_FOYER/quart"
mb_rep "$MB_FOYER/quart/quart_libre"
mb_poser "$MB_REP/fichiers/QUESTIONS" "$MB_FOYER/quart/quart_libre/QUESTIONS"
mb_attendu "thompson-1973-posix-minix-1991-deborah-fsf-lts"
