# Niveau 7.5 : sources du modèle (en-tête privé de sa protection), makefile
# saboté, et le programme « de production » compilé avec le biais.
S="$MB_REP/fichiers/src"
install -d -m 755 /srv/observatoire/modele
if [ ! -x /srv/observatoire/modele/houle.prod ]; then
    gcc -Wall -DBIAIS=80 "$S/houle.c" "$S/calcul.c" "$S/trace.c" -o /srv/observatoire/modele/houle.prod
    chmod 755 /srv/observatoire/modele/houle.prod
fi
m="$MB_FOYER/modele"
if mb_comme_compte test -d "$m" && [ "${MB_FORCER:-0}" != 1 ]; then
    return 0
fi
mb_rep "$m"
for f in houle.c calcul.c trace.c trace.h; do
    MB_FORCER=1 mb_ecrire "$m/$f" 640 < "$S/$f"
done
# calcul.h perd sa protection contre la double inclusion
grep -v 'CALCUL_H' "$S/calcul.h" | MB_FORCER=1 mb_ecrire "$m/calcul.h" 640
MB_FORCER=1 mb_ecrire "$m/makefile" 640 < "$MB_REP/fichiers/makefile.abime"
mb_comme_compte sh -c 'rm -f "$1"/*.o "$1/houle" "$1/houle_debug"' sh "$m"
MB_FORCER=1 mb_poser "$MB_REP/fichiers/RECETTE" "$m/RECETTE"
