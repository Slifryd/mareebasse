# Niveau 2.4 : trois portes aux droits déréglés, dans le répertoire du joueur.
portes="$MB_FOYER/portes"
if mb_comme_compte test -d "$portes" && [ "${MB_FORCER:-0}" != 1 ]; then
    return 0
fi
c="${MB_BALISE##*-}"
# Les deux derniers caractères sont brouillés (rot13) dans le script : on
# les obtient en l'exécutant, pas en le lisant.
brouille=$(printf '%s' "${c:4:2}" | tr 'a-m' 'n-z')

mb_comme_compte bash -s -- "$portes" "${c:0:2}" "${c:2:1}" "${c:3:1}" "$brouille" <<'FIN'
portes="$1"
if [ -d "$portes" ]; then chmod -R u+rwx "$portes"; rm -rf "$portes"; fi
umask 077
mkdir -p "$portes/porte_1" "$portes/porte_2" "$portes/porte_3"
cd "$portes" || exit 1

cat > porte_1/suite.txt <<TEXTE
PORTE 1 FRANCHIE.
Caractères 1 et 2 de la balise : $2

La porte 2 a le droit x, mais pas le droit r : tu peux la traverser, pas
la lister. « ls porte_2 » sera refusé. Mais si tu connais le nom d'un
fichier qui s'y trouve, tu peux l'atteindre. Il s'appelle : passage.txt
TEXTE

cat > porte_2/passage.txt <<TEXTE
PORTE 2 FRANCHIE, sans toucher à ses droits.
Caractère 3 de la balise : $3

La porte 3 a le droit r, mais pas le droit x : tu peux lire les noms
qu'elle contient, mais pas atteindre les fichiers. Ajoute-lui, en
symbolique, le seul droit qui manque. Puis occupe-toi de coffre.txt.
TEXTE

cat > porte_3/coffre.txt <<TEXTE
COFFRE OUVERT.
Caractère 4 de la balise : $4

Dernière étape : le fichier ouvre.sh est un programme, mais personne n'a
le droit de l'exécuter. Rends-le exécutable pour toi, puis lance-le :
    ./ouvre.sh
(Un programme du répertoire courant se lance avec ./ devant son nom.)
TEXTE

cat > porte_3/ouvre.sh <<TEXTE
#! /bin/bash
# Ce programme affiche les deux derniers caractères. Les lire ici ne suffit
# pas : ils sont brouillés, il faut l'exécuter.
printf 'Caractères 5 et 6 de la balise : '
printf '%s\n' '$5' | tr 'n-z' 'a-m'
TEXTE

chmod 000 porte_3/coffre.txt
chmod 600 porte_3/ouvre.sh
chmod 400 porte_3
chmod 100 porte_2
chmod 000 porte_1
chmod 750 "$portes"
FIN
mb_poser "$MB_REP/fichiers/LISEZ-MOI" "$portes/LISEZ-MOI"
