# Niveau 7.6 : librairie statique et dynamique ; dernier message de Solenn.
cat <<'FIN' | tr 'A-Za-z' 'O-ZA-No-za-n' > /srv/observatoire/dernier_quart.msg
15 novembre, 02 h 17. Mon compte est verrouille, le modele est fausse.
Les mesures brutes sont sur ma cle. Je pars relever l'echelle a la main.
Je suis au phare de Roc'h Gwenn. Solenn.
FIN
chmod 644 /srv/observatoire/dernier_quart.msg
j="$MB_FOYER/julius"
if mb_comme_compte test -d "$j" && [ "${MB_FORCER:-0}" != 1 ]; then
    return 0
fi
mb_rep "$j"
for d in include src build lib bin; do mb_rep "$j/$d"; done
MB_FORCER=1 mb_ecrire "$j/include/julius.h" 640 < "$MB_REP/fichiers/src/julius.h"
MB_FORCER=1 mb_ecrire "$j/src/julius.c" 640 < "$MB_REP/fichiers/src/julius.c"
MB_FORCER=1 mb_ecrire "$j/src/dechiffre.c" 640 < "$MB_REP/fichiers/src/dechiffre.c"
MB_FORCER=1 mb_poser "$MB_REP/fichiers/RECETTE" "$j/RECETTE"
