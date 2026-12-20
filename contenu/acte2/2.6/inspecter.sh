# Niveau 2.6 : comptes, groupes, puis accès réellement tentés depuis trois
# comptes (enqueteur, veille, et un compte hors de tout groupe utile).
mb_inspecter() {
    local c=/srv/cellule uid fichier
    comme() { local qui="$1"; shift; runuser -u "$qui" -- "$@"; }

    uid=$(id -u enqueteur 2>/dev/null)
    mb_constat "point 1 : le compte enqueteur existe" test -n "$uid"
    mb_constat "point 1 : enqueteur a un mot de passe utilisable" \
        sh -c 'test "$(passwd -S enqueteur 2>/dev/null | cut -d" " -f2)" = P'
    mb_constat "point 2 : le groupe crise existe, avec quart et enqueteur pour membres" \
        sh -c 'm=",$(getent group crise | cut -d: -f4),"; case "$m" in *,quart,*) ;; *) exit 1;; esac; case "$m" in *,enqueteur,*) ;; *) exit 1;; esac'
    mb_constat "point 2 : enqueteur est administrateur du groupe crise" \
        sh -c 'a=",$(awk -F: "\$1 == \"crise\" { print \$3 }" /etc/gshadow),"; case "$a" in *,enqueteur,*) ;; *) exit 1;; esac'
    mb_constat "point 3 : le compte fantome et le groupe fantomes ont disparu" \
        sh -c '! getent passwd fantome && ! getent group fantomes'

    mb_constat "point 4a : n'importe quel compte peut déposer un fichier dans public" \
        comme veille sh -c 'f="$1/public/.essai_$$"; touch "$f" && rm -f "$f"' sh "$c"
    mb_constat "point 4b : le répertoire groupe appartient au groupe crise" \
        test "$(stat -c %G "$c/groupe" 2>/dev/null)" = "crise"
    if [ -n "$uid" ]; then
        mb_constat "point 4b : un membre du groupe crise peut créer et supprimer dans groupe" \
            comme enqueteur sh -c 'f="$1/groupe/.essai_$$"; touch "$f" && rm -f "$f"' sh "$c"
    else
        mb_echec "point 4b : un membre du groupe crise peut créer et supprimer dans groupe"
    fi
    mb_constat "point 4b : un compte hors du groupe ne peut ni lister ni entrer dans groupe" \
        sh -c 'test -d "$1/groupe" && ! runuser -u veille -- ls "$1/groupe" && ! runuser -u veille -- test -x "$1/groupe"' sh "$c"

    fichier=$(find "$c/prive" -maxdepth 1 -type f 2>/dev/null | head -n 1)
    mb_constat "point 4c : prive contient au moins un fichier" test -n "$fichier"
    mb_constat "point 4c : un autre compte ne peut pas lister prive, ni y écrire" \
        sh -c 'test -d "$1/prive" && ! runuser -u veille -- ls "$1/prive" && ! runuser -u veille -- touch "$1/prive/.essai"' sh "$c"
    if [ -n "$fichier" ]; then
        mb_constat "point 4c : celui qui connaît le nom exact du fichier peut le lire" \
            comme veille cat "$fichier"
    else
        mb_echec "point 4c : celui qui connaît le nom exact du fichier peut le lire"
    fi
}
