# Niveau 7.1 : fabrique les paquets .deb du dépôt interne.
#   fabriquer_paquets <xxx> <yyy>
fabriquer_paquets() {
    local xxx="$1" yyy="$2" t d masque
    # dpkg-deb refuse un répertoire de contrôle aux droits trop fermés
    masque=$(umask); umask 022
    t=$(mktemp -d)
    controle() {  # controle <répertoire> <nom> <version> <description>
        mkdir -p "$1/DEBIAN"
        printf 'Package: %s\nVersion: %s\nArchitecture: all\nMaintainer: Observatoire de Port-Brevelle <permanence@semaphore>\nSection: misc\nPriority: optional\nDescription: %s\n' "$2" "$3" "$4" > "$1/DEBIAN/control"
    }
    d="$t/lecteur-trames"; mkdir -p "$d/usr/bin"
    controle "$d" lecteur-trames 1.0 "lecteur des trames des maregraphes de l observatoire"
    cat > "$d/usr/bin/lecteur-trames" <<FIN
#!/bin/sh
# lecteur-trames : outil de la permanence
if dpkg -s rejeu-ltm 2>/dev/null | grep -q '^Status: install ok installed'; then
    echo "lecteur-trames : le paquet rejeu-ltm intercepte les trames. Purge-le d abord." >&2
    exit 1
fi
echo "lecteur-trames : trames lues sans interception. xxx = $xxx"
FIN
    chmod 755 "$d/usr/bin/lecteur-trames"

    d="$t/sonde-maree"; mkdir -p "$d/usr/bin" "$d/usr/share/sonde-maree"
    controle "$d" sonde-maree 2.1 "sonde manuelle de S. Kerbrat pour le releve des echelles de maree"
    printf '#!/bin/sh\necho "sonde-maree : lecture manuelle de l echelle."\n' > "$d/usr/bin/sonde-maree"
    chmod 755 "$d/usr/bin/sonde-maree"
    echo "Scellé du paquet." > "$d/usr/share/sonde-maree/scelle_$yyy"
    echo "Notice de la sonde." > "$d/usr/share/sonde-maree/notice.txt"

    d="$t/rejeu-ltm"; mkdir -p "$d/usr/bin" "$d/etc"
    controle "$d" rejeu-ltm 0.9 "outil de maintenance Littoral Telemetrie (rejeu de trames)"
    printf '#!/bin/sh\necho "rejeu-ltm : maintenance en cours."\n' > "$d/usr/bin/rejeu-ltm"
    chmod 755 "$d/usr/bin/rejeu-ltm"
    echo "source = /srv/observatoire/releves/2026-10-31.dat" > "$d/etc/rejeu-ltm.conf"
    echo "/etc/rejeu-ltm.conf" > "$d/DEBIAN/conffiles"

    install -d -m 755 /srv/depot-apt /srv/observatoire/scelles/paquets
    dpkg-deb --root-owner-group --build "$t/lecteur-trames" /srv/depot-apt/lecteur-trames_1.0_all.deb >/dev/null
    dpkg-deb --root-owner-group --build "$t/rejeu-ltm" /srv/depot-apt/rejeu-ltm_0.9_all.deb >/dev/null
    dpkg-deb --root-owner-group --build "$t/sonde-maree" /srv/observatoire/scelles/paquets/sonde-maree_2.1_all.deb >/dev/null
    ( cd /srv/depot-apt && dpkg-scanpackages -m . 2>/dev/null > Packages && gzip -kf Packages )
    chmod -R a+rX /srv/depot-apt /srv/observatoire/scelles/paquets
    find "$t" -delete
    umask "$masque"
}
