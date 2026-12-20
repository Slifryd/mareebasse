#!/bin/bash
# Marée basse — génération des niveaux.
# Exécuté par root à chaque démarrage du conteneur. Peut être rejoué sans
# risque : la graine est conservée, les fichiers déjà présents chez le joueur
# ne sont pas remplacés.

set -u
umask 077
export LC_ALL=C.UTF-8
# shellcheck disable=SC1091
. "${MB_LIB:-/usr/local/lib/maree-basse}/lib/commun.sh"
[ "$(id -u)" = 0 ] || mb_mourir "generer.sh : à lancer sous root."

install -d -o mbmoteur -g mbmoteur -m 700 "$MB_ETAT" "$MB_ETAT/attendus" "$MB_ETAT/essais"

# 1. Graine : propre à l'installation, tirée une seule fois
if [ ! -s "$MB_ETAT/graine" ]; then
    graine="${MB_GRAINE:-}"
    [ -n "$graine" ] || graine=$(head -c 48 /dev/urandom | base64 | tr -dc 'A-Za-z0-9' | head -c 32)
    printf '%s\n' "$graine" > "$MB_ETAT/graine"
    echo "generer : nouvelle graine tirée."
fi
touch "$MB_ETAT/journal.tsv"

# 2. Comptes de jeu : répertoire personnel et mot de passe
comptes=$(
    for acte in $(mb_actes); do
        mb_lire_conf "$acte/acte.conf" MB_ACTE_COMPTE
        mb_lire_conf "$acte/acte.conf" MB_ACTE_SUIVANT
    done | grep -v '^$' | sort -u
)
for compte in $comptes; do
    foyer=$(getent passwd "$compte" | cut -d: -f6)
    [ -n "$foyer" ] || { mb_erreur "generer : compte absent : $compte"; continue; }
    if [ ! -d "$foyer" ]; then
        cp -a /etc/skel "$foyer"
        chmod 750 "$foyer"
        chown -R "$compte:$compte" "$foyer"
    fi
    chmod 750 "$foyer"
    printf '%s:%s\n' "$compte" "$(mb_motdepasse "$compte")" | chpasswd
done

# 3. Niveaux : réponse attendue par défaut (la balise), puis preparer.sh
erreurs=0
while IFS=$'\t' read -r id rep; do
    [ -n "$id" ] || continue
    mb_empreinte "$id" "$(mb_balise "$id")" > "$MB_ETAT/attendus/$id"
    if ! mb_preparer_niveau "$id"; then
        mb_erreur "generer : échec de preparer.sh pour le niveau $id"
        erreurs=$((erreurs + 1))
    fi
done < <(mb_lister_niveaux)

# 4. Fiches réflexes : copiées dans ~/memo du compte de chaque acte
for acte in $(mb_actes); do
    MB_COMPTE=$(mb_lire_conf "$acte/acte.conf" MB_ACTE_COMPTE)
    fiches=$(mb_lire_conf "$acte/acte.conf" MB_ACTE_FICHES)
    foyer=$(getent passwd "$MB_COMPTE" | cut -d: -f6)
    [ -n "$foyer" ] || continue
    mb_rep "$foyer/memo" 750
    for fiche in $fiches; do
        src="$MB_CONTENU/commun/memo/$fiche.txt"
        [ -f "$src" ] || { mb_erreur "generer : fiche absente : $fiche"; continue; }
        mb_comme_compte sh -c 'cat > "$1"' sh "$foyer/memo/$fiche.txt" < "$src"
    done
done

chown -R mbmoteur:mbmoteur "$MB_ETAT"
nb=$(mb_lister_niveaux | wc -l)
echo "generer : $nb niveau(x) préparé(s), $erreurs erreur(s)."
[ "$erreurs" -eq 0 ]
