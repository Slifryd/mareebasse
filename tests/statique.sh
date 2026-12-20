#!/bin/bash
# Marée basse — contrôles statiques, à lancer depuis la racine du projet,
# sans Docker : syntaxe des scripts et cohérence des répertoires de niveau.

set -u
cd "$(dirname "$0")/.." || exit 1
erreurs=0
signaler() { echo "[ECHEC] $*"; erreurs=$((erreurs + 1)); }

# 1. Syntaxe Bash
for f in moteur/bin/* moteur/libexec/* moteur/lib/*.sh moteur/generer.sh \
         socle/*.sh socle/gardes/* tests/*.sh \
         contenu/*/*/preparer.sh contenu/*/*/verifier.sh contenu/*/*/inspecter.sh contenu/*/*/decor.sh contenu/*/*/decor/*.sh; do
    [ -f "$f" ] || continue
    bash -n "$f" 2>/dev/null || signaler "syntaxe : $f"
done
if command -v shellcheck >/dev/null; then
    shellcheck -x -S warning moteur/bin/* moteur/libexec/* moteur/lib/*.sh moteur/generer.sh socle/*.sh ||
        signaler "shellcheck signale des avertissements"
else
    echo "(shellcheck absent : contrôle ignoré)"
fi

# 2. Cohérence des niveaux
lire() { sed -n "s/^$2=\"\\([^\"]*\\)\".*\$/\\1/p" "$1" | head -n 1; }
vus=""
for conf in contenu/*/*/niveau.conf; do
    rep=$(dirname "$conf"); id=$(lire "$conf" MB_ID)
    [ "$id" = "$(basename "$rep")" ] || signaler "$rep : MB_ID=\"$id\" ne correspond pas au nom du répertoire"
    case " $vus " in *" $id "*) signaler "$id : identifiant en double" ;; esac
    vus="$vus $id"
    for var in MB_TITRE MB_COMPTE MB_VALIDATION; do
        [ -n "$(lire "$conf" "$var")" ] || signaler "$id : $var manquant"
    done
    grep -q "^$(lire "$conf" MB_COMPTE)	" socle/comptes.tsv || signaler "$id : compte inconnu de socle/comptes.tsv"
    [ -s "$rep/objectif.txt" ] || signaler "$id : objectif.txt manquant"
    [ -s "$rep/indices/1.txt" ] && [ -s "$rep/indices/2.txt" ] || signaler "$id : il faut au moins deux indices"
    [ -f "$rep/../acte.conf" ] || signaler "$id : acte.conf manquant dans l'acte"
    case "$(lire "$conf" MB_VALIDATION)" in
        balise) ;;
        verifier) [ -f "$rep/verifier.sh" ] || signaler "$id : verifier.sh manquant" ;;
        *) signaler "$id : MB_VALIDATION doit valoir balise ou verifier" ;;
    esac
    if [ "$(lire "$conf" MB_INSPECTION)" = "oui" ]; then
        [ -f "$rep/inspecter.sh" ] || signaler "$id : inspecter.sh manquant"
    fi
    [ -f "tests/solutions/$id.sh" ] || signaler "$id : solution de référence manquante"
done
for acte in contenu/*/acte.conf; do
    for fiche in $(lire "$acte" MB_ACTE_FICHES); do
        [ -f "contenu/commun/memo/$fiche.txt" ] || signaler "$acte : fiche absente : $fiche"
    done
done

# 3. Règles sudo
if command -v visudo >/dev/null; then
    visudo -cf socle/sudoers.d/maree-basse >/dev/null 2>&1 || signaler "sudoers invalide"
fi

n=$(echo $vus | wc -w)
echo "Contrôles statiques : $n niveau(x), $erreurs erreur(s)."
[ "$erreurs" -eq 0 ]
