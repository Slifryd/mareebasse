# Marée basse — fonctions communes des gardes sudo.
# Une garde porte le nom d'une commande du cours (mandb, mount, adduser...).
# Elle refuse tout argument hors du périmètre du niveau, puis exécute la
# vraie commande par son chemin absolu.

# Une fois la garde lancée, on retire le répertoire des gardes du chemin :
# la vraie commande, et celles qu'elle appelle à son tour, ne doivent pas
# retomber sur une garde.
export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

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

# garde_parmi <valeur> <valeurs admises...> : vrai si la valeur est admise
garde_parmi() {
    local v="$1" a; shift
    for a in "$@"; do [ "$v" = "$a" ] && return 0; done
    return 1
}
