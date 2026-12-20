# Marée basse — fonctions communes des gardes sudo.
# Une garde porte le nom d'une commande du cours (mandb, mount, adduser...).
# Elle refuse tout argument hors du périmètre du niveau, puis exécute la
# vraie commande par son chemin absolu.

garde_refuser() {
    printf 'Refusé par la permanence : %s\n' "$1" >&2
    printf '(sudo n'"'"'est ouvert ici que pour ce que le niveau demande.)\n' >&2
    exit 1
}

# garde_sans_joker <arguments...> : refuse les caractères à risque
garde_sans_joker() {
    local a
    for a in "$@"; do
        case "$a" in
            *[\*\?\[\]\;\&\|\$\`\\]*|*..*) garde_refuser "argument non admis : $a" ;;
        esac
    done
}
