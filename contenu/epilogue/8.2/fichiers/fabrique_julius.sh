# Niveau 8.2 : fabrique les paquets libjulius et libjulius-dev.
#   fabriquer_julius <répertoire des sources de 7.6> <décalage de passation>
fabriquer_julius() {
    local src="$1" k="$2" t d arch masque dest=/srv/observatoire/passation/paquets
    masque=$(umask); umask 022
    t=$(mktemp -d); arch=$(dpkg --print-architecture)
    controle() {  # controle <répertoire> <nom> <description> [dépendance]
        mkdir -p "$1/DEBIAN"
        printf 'Package: %s\nVersion: 1.0\nArchitecture: %s\nMaintainer: Observatoire de Port-Brevelle <permanence@semaphore>\nSection: libs\nPriority: optional\n' "$2" "$arch" > "$1/DEBIAN/control"
        [ -n "${4:-}" ] && printf 'Depends: %s\n' "$4" >> "$1/DEBIAN/control"
        printf 'Description: %s\n' "$3" >> "$1/DEBIAN/control"
    }
    d="$t/libjulius"; mkdir -p "$d/usr/lib"
    controle "$d" libjulius "librairie julius (chiffre par decalage), version dynamique"
    gcc -Wall -fPIC -shared "$src/julius.c" -o "$d/usr/lib/libjulius.so"
    echo "activate-noawait ldconfig" > "$d/DEBIAN/triggers"

    d="$t/libjulius-dev"; mkdir -p "$d/usr/lib" "$d/usr/include" "$d/usr/share/man/man3"
    controle "$d" libjulius-dev "librairie julius : version statique, en-tete et manuel" "libjulius"
    gcc -Wall -c "$src/julius.c" -o "$t/julius.o"
    ar qs "$d/usr/lib/libjulius.a" "$t/julius.o" 2>/dev/null
    install -m 644 "$src/julius.h" "$d/usr/include/julius.h"
    cat > "$t/julius_decale.3" <<FIN
.TH JULIUS_DECALE 3 "novembre 2026" "Observatoire de Port-Brevelle" "Librairie julius"
.SH NOM
julius_decale \- chiffre ou dechiffre un texte par decalage de l'alphabet
.SH SYNOPSIS
.B #include <julius.h>
.sp
.BI "void julius_decale(char *" texte ", int " decalage ");"
.sp
Edition de liens :
.B \-ljulius
.SH DESCRIPTION
Recule chaque lettre de
.I texte
de
.I decalage
rangs dans l'alphabet. Les chiffres, la ponctuation et les espaces sont
laisses tels quels. Un decalage negatif avance les lettres : c'est ainsi
qu'on chiffre.
.SH NOTES
Convention de l'Observatoire : les messages de passation sont chiffres
avec le decalage
.B $k
\&.
.SH VOIR AUSSI
.BR chiffre (1),
.BR dechiffre (1)
FIN
    gzip -n -c "$t/julius_decale.3" > "$d/usr/share/man/man3/julius_decale.3.gz"

    install -d -m 755 /srv/observatoire/passation "$dest"
    find "$dest" -name '*.deb' -delete
    dpkg-deb --root-owner-group --build "$t/libjulius" "$dest/libjulius_1.0_$arch.deb" >/dev/null
    dpkg-deb --root-owner-group --build "$t/libjulius-dev" "$dest/libjulius-dev_1.0_$arch.deb" >/dev/null
    chmod -R a+rX "$dest"
    find "$t" -delete
    umask "$masque"
}
