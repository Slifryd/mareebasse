# Marée basse — fonctions communes du moteur.
# Ce fichier est chargé (source) par mb-moteur, mb-inspecter et generer.sh.
# Il ne contient aucun secret : les secrets sont dans $MB_ETAT.

# Chemin de recherche fixe. Sous sudo, le chemin commence par le répertoire
# des gardes (mount, chown, passwd...) : le moteur, lui, veut les vraies commandes.
export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

MB_LIB="${MB_LIB:-/usr/local/lib/maree-basse}"
MB_ETAT="${MB_ETAT:-/var/lib/maree-basse/moteur}"
MB_PARTAGE="${MB_PARTAGE:-/usr/local/share/maree-basse}"
MB_CONTENU="$MB_PARTAGE/contenu"
MB_GROUPE_JOUEURS="joueurs"
MB_PREMIER_COMPTE="stagiaire"
MB_PREMIER_MDP="premierquart"

mb_erreur() { printf '%s\n' "$*" >&2; }
mb_mourir() { mb_erreur "$*"; exit 1; }

# --- Graine, empreintes, aléa -------------------------------------------------

mb_sha() { printf '%s' "$1" | sha256sum | cut -d' ' -f1; }
mb_graine() { cat "$MB_ETAT/graine"; }

# Balise d'un niveau : MB-<niveau>-<6 caractères hexadécimaux>
mb_balise() {
    local h
    h=$(mb_sha "$(mb_graine):balise:$1")
    printf 'MB-%s-%s\n' "$1" "${h:0:6}"
}

# Empreinte d'une réponse pour un niveau (ce qui est stocké dans attendus/)
mb_empreinte() { mb_sha "$(mb_graine):reponse:$1:$2"; }

# Entier déterministe dans [0, max[ pour une clé donnée
mb_alea() {
    local h
    h=$(mb_sha "$(mb_graine):alea:$1")
    echo $(( 16#${h:0:8} % $2 ))
}

# Mot de passe d'un compte de jeu : trois mots et deux chiffres
mb_motdepasse() {
    local h n mots
    if [ "$1" = "$MB_PREMIER_COMPTE" ]; then
        echo "$MB_PREMIER_MDP"
        return
    fi
    mapfile -t mots < "$MB_LIB/lib/mots.txt"
    n=${#mots[@]}
    h=$(mb_sha "$(mb_graine):compte:$1")
    printf '%s-%s-%s-%02d\n' \
        "${mots[$(( 16#${h:0:6} % n ))]}" \
        "${mots[$(( 16#${h:6:6} % n ))]}" \
        "${mots[$(( 16#${h:12:6} % n ))]}" \
        "$(( 16#${h:18:4} % 100 ))"
}

# --- Niveaux et actes ---------------------------------------------------------

# Lit une variable MB_X="valeur" dans un fichier .conf sans l'exécuter
mb_lire_conf() { sed -n "s/^$2=\"\\([^\"]*\\)\".*\$/\\1/p" "$1" | head -n 1; }

# Liste triée : identifiant <TAB> répertoire
mb_lister_niveaux() {
    local f
    if [ -z "${MB__NIVEAUX:-}" ]; then
        MB__NIVEAUX=$(
            for f in "$MB_CONTENU"/*/*/niveau.conf; do
                [ -f "$f" ] || continue
                printf '%s\t%s\n' "$(mb_lire_conf "$f" MB_ID)" "$(dirname "$f")"
            done | sort -t. -k1,1n -k2,2n
        )
    fi
    [ -n "$MB__NIVEAUX" ] && printf '%s\n' "$MB__NIVEAUX"
}

mb_rep_niveau() { mb_lister_niveaux | awk -F'\t' -v id="$1" '$1 == id { print $2 }'; }

# Répertoires des actes, dans l'ordre de leur premier niveau
mb_actes() { mb_lister_niveaux | cut -f2 | sed 's|/[^/]*$||' | awk '!vu[$0]++'; }

# Charge niveau.conf et acte.conf dans les variables MB_*
mb_charger_niveau() {
    local rep
    rep=$(mb_rep_niveau "$1")
    [ -n "$rep" ] || return 1
    MB_REP="$rep"
    MB_FACULTATIF="non"; MB_INSPECTION="non"; MB_MONTAGE="non"
    MB_GARDES=""; MB_REEMPLOIS=""; MB_NOTIONS=""
    MB_ACTE_SUIVANT=""; MB_ACTE_FICHES=""; MB_ACTE_BILAN="non"
    # shellcheck disable=SC1090,SC1091
    . "$rep/niveau.conf"
    # shellcheck disable=SC1090,SC1091
    . "$rep/../acte.conf"
}

mb_niveaux_acte() { mb_lister_niveaux | awk -F'\t' -v a="$1" 'index($2, a "/") == 1 { print $1 }'; }

# --- Journal et progression ---------------------------------------------------

# mb_journal <compte> <type> <niveau> <détail>
mb_journal() {
    printf '%s\t%s\t%s\t%s\t%s\n' "$(date '+%F %T')" "$1" "$2" "$3" "$4" >> "$MB_ETAT/journal.tsv"
}

mb_est_valide() {
    awk -F'\t' -v n="$1" '$3 == "validation" && $4 == n { ok = 1 } END { exit !ok }' "$MB_ETAT/journal.tsv"
}

# mb_compter <type> <niveau>
mb_compter() {
    awk -F'\t' -v t="$1" -v n="$2" '$3 == t && $4 == n { c++ } END { print c + 0 }' "$MB_ETAT/journal.tsv"
}

mb_acte_complet() {
    local id rep
    for id in $(mb_niveaux_acte "$1"); do
        rep=$(mb_rep_niveau "$id")
        [ "$(mb_lire_conf "$rep/niveau.conf" MB_FACULTATIF)" = "oui" ] && continue
        mb_est_valide "$id" || return 1
    done
    return 0
}

# Un acte est ouvert s'il est le premier ou si le précédent est complet
mb_acte_ouvert() {
    local a precedent=""
    for a in $(mb_actes); do
        if [ "$a" = "$1" ]; then
            [ -z "$precedent" ] && return 0
            mb_acte_complet "$precedent"
            return
        fi
        precedent="$a"
    done
    return 1
}

# Premier niveau obligatoire non validé du compte, dans un acte ouvert
mb_niveau_courant() {
    local id rep
    while IFS=$'\t' read -r id rep; do
        [ "$(mb_lire_conf "$rep/niveau.conf" MB_COMPTE)" = "$1" ] || continue
        [ "$(mb_lire_conf "$rep/niveau.conf" MB_FACULTATIF)" = "oui" ] && continue
        mb_est_valide "$id" && continue
        mb_acte_ouvert "${rep%/*}" || continue
        echo "$id"
        return 0
    done < <(mb_lister_niveaux)
    return 1
}

# Enregistre la réussite du niveau chargé et affiche la suite
mb_reussir() {
    local joueur="$1" acte
    mb_est_valide "$MB_ID" || mb_journal "$joueur" validation "$MB_ID" "-"
    printf '\n[OK] Niveau %s validé : %s\n' "$MB_ID" "$MB_TITRE"
    [ -f "$MB_REP/reussite.txt" ] && { echo; cat "$MB_REP/reussite.txt"; }
    acte="${MB_REP%/*}"
    if mb_acte_complet "$acte"; then
        echo
        [ -f "$acte/cloture.txt" ] && cat "$acte/cloture.txt"
        if [ -n "$MB_ACTE_SUIVANT" ]; then
            printf '\nCompte suivant : %s\nMot de passe   : %s\n' \
                "$MB_ACTE_SUIVANT" "$(mb_motdepasse "$MB_ACTE_SUIVANT")"
            printf 'Pour changer de compte : su - %s\n' "$MB_ACTE_SUIVANT"
            printf 'Ou, depuis ta machine  : ssh -p 2222 -l %s localhost\n' "$MB_ACTE_SUIVANT"
        fi
        [ "$MB_ACTE_BILAN" = "oui" ] && mb_bilan
    else
        printf '\nTape « carnet » pour voir la suite.\n'
    fi
}

# Bilan de fin de partie, tiré du journal
mb_bilan() {
    local total
    total=$(mb_lister_niveaux | wc -l)
    awk -F'\t' -v total="$total" '
        NR == 1 { debut = $1 }
        { fin = $1 }
        $3 == "validation" && !vu[$4]++ { valides++ }
        $3 == "indice" { indices++ }
        $3 == "verification" { verifs++ }
        $3 == "echec" { echecs++ }
        END {
            print ""
            print "BILAN DE L\047ENQUÊTE"
            printf "  niveaux validés          : %d sur %d (quarts libres compris)\n", valides, total
            printf "  indices consultés        : %d\n", indices
            printf "  passages au banc d\047essai : %d\n", verifs
            printf "  balises refusées         : %d\n", echecs
            printf "  premier quart            : %s\n", debut
            printf "  dernier quart            : %s\n", fin
        }' "$MB_ETAT/journal.tsv"
}

# --- Préparation des niveaux (exécutée par root) ------------------------------

# Exécute une commande sous le compte du niveau : toute écriture dans un
# répertoire personnel passe par ici, jamais par root directement.
mb_comme_compte() { runuser -u "$MB_COMPTE" -- "$@"; }

# mb_rep <répertoire> [mode] : crée un répertoire appartenant au compte
mb_rep() {
    mb_comme_compte mkdir -p "$1"
    mb_comme_compte chmod "${2:-750}" "$1"
}

# mb_poser <gabarit> <destination> [mode] : installe un fichier du niveau.
# @BALISE@ et @COMPTE@ sont remplacés. Un fichier existant est conservé,
# sauf si MB_FORCER=1 (carnet --rejouer).
mb_poser() {
    local src="$1" dst="$2" mode="${3:-640}"
    if mb_comme_compte test -e "$dst" && [ "${MB_FORCER:-0}" != 1 ]; then
        return 0
    fi
    sed "s/@BALISE@/$MB_BALISE/g; s/@COMPTE@/$MB_COMPTE/g" "$src" |
        mb_comme_compte sh -c 'rm -f "$1" && cat > "$1" && chmod "$2" "$1"' sh "$dst" "$mode"
}

# mb_attendu <réponse> : remplace la réponse attendue du niveau (réponse calculée)
mb_attendu() {
    mb_empreinte "$MB_NIVEAU" "$1" > "$MB_ETAT/attendus/$MB_NIVEAU"
}

# mb_preparer_niveau <identifiant>
mb_preparer_niveau() {
    (
        mb_charger_niveau "$1" || mb_mourir "niveau inconnu : $1"
        [ -f "$MB_REP/preparer.sh" ] || exit 0
        MB_NIVEAU="$MB_ID"
        MB_BALISE=$(mb_balise "$MB_ID")
        MB_FOYER=$(getent passwd "$MB_COMPTE" | cut -d: -f6)
        [ -n "$MB_FOYER" ] || mb_mourir "compte absent : $MB_COMPTE"
        set -e
        # shellcheck disable=SC1090,SC1091
        . "$MB_REP/preparer.sh"
    )
}

# mb_ecrire <destination> [mode] : écrit l'entrée standard dans un fichier du
# compte, avec la même règle de conservation que mb_poser.
mb_ecrire() {
    local dst="$1" mode="${2:-640}"
    if mb_comme_compte test -e "$dst" && [ "${MB_FORCER:-0}" != 1 ]; then
        cat > /dev/null
        return 0
    fi
    mb_comme_compte sh -c 'rm -f "$1" && cat > "$1" && chmod "$2" "$1"' sh "$dst" "$mode"
}

# mb_ecrire_sys <destination> [mode] : écrit l'entrée standard dans un fichier
# système appartenant à root (jamais dans un répertoire inscriptible par un joueur).
mb_ecrire_sys() { install -D -o root -g root -m "${2:-644}" /dev/stdin "$1"; }

# mb_hex <n> <clé> : n caractères hexadécimaux déterministes (leurres)
mb_hex() {
    local h
    h=$(mb_sha "$(mb_graine):hex:$2")
    printf '%s' "${h:0:$1}"
}
