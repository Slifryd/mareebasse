# Niveau 0.2 : cas d'essai. Les indicatifs sont tirés au hasard à chaque
# exécution : recopier une sortie attendue ne sert à rien.
mb_essais() {
    local script="$MB_FOYER/essai_radio/accuse.sh"
    local stations=(Brevelle Roch-Gwenn Kerlan Penhir Trevor Goulven)
    local a b
    a="${stations[RANDOM % ${#stations[@]}]}-$((RANDOM % 90 + 10))"
    b="${stations[RANDOM % ${#stations[@]}]}-$((RANDOM % 90 + 10))"

    echo "Reçu, $a. Ici sémaphore." | mb_cas indicatif-1 0 vide "\"$script\" $a"
    echo "Reçu, $b. Ici sémaphore." | mb_cas indicatif-2 0 vide "\"$script\" $b"
    : | mb_cas sans-argument 1 nonvide "\"$script\""
}
