# Niveau 2.1 : rapport abîmé à réparer avec vi, emacs et nano.
# shellcheck disable=SC1090,SC1091
. "$MB_REP/fichiers/outil.sh"
mb_rep "$MB_FOYER/rapport"
rapport_abime "$MB_REP/fichiers/rapport.src" | mb_ecrire "$MB_FOYER/rapport/rapport_incident.txt" 640
paragraphe_manquant "$MB_REP/fichiers/rapport.src" | mb_ecrire "$MB_FOYER/rapport/paragraphe_manquant.txt" 640
printf 'Annotations de relecture\n------------------------\n' | mb_ecrire "$MB_FOYER/rapport/annotations.txt" 640
mb_poser "$MB_REP/fichiers/A_FAIRE" "$MB_FOYER/rapport/A_FAIRE"
if [ "${MB_FORCER:-0}" = 1 ]; then
    mb_comme_compte rm -f "$MB_FOYER/rapport/rapport_final.txt"
fi
