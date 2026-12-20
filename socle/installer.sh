#!/bin/bash
# Marée basse — installation du jeu dans le système.
# Utilisé par le Dockerfile ; peut aussi servir à un essai sur une machine
# Linux jetable (jamais sur un poste de travail : il crée des comptes).
#   installer.sh <racine du projet> [--docker]

set -eu
RACINE="${1:?usage : installer.sh <racine du projet> [--docker]}"
MODE="${2:-}"
[ "$(id -u)" = 0 ] || { echo "installer.sh : à lancer sous root." >&2; exit 1; }

LIB=/usr/local/lib/maree-basse
LIBEXEC=/usr/local/libexec/maree-basse
PARTAGE=/usr/local/share/maree-basse

# 1. Groupes
for g in joueurs cellule observatoire prestataires; do
    getent group "$g" >/dev/null || groupadd "$g"
done

# 2. Compte du moteur
getent passwd mbmoteur >/dev/null ||
    useradd --system --uid 900 --user-group --no-create-home --home-dir /nonexistent \
        --shell /usr/sbin/nologin --comment "Moteur de jeu Maree basse" mbmoteur

# 3. Comptes de jeu et comptes des personnages
grep -v '^#' "$RACINE/socle/comptes.tsv" | while IFS=$'\t' read -r nom uid shell groupes gecos; do
    [ -n "$nom" ] || continue
    getent passwd "$nom" >/dev/null && continue
    if [ ! -x "$shell" ]; then
        echo "installer : shell $shell absent, $nom reçoit /bin/bash" >&2
        shell=/bin/bash
    fi
    useradd --uid "$uid" --user-group --create-home --shell "$shell" \
        --groups "$groupes" --comment "$gecos" "$nom"
    chmod 750 "/home/$nom"
done
# Second compte d'UID 0 créé par le saboteur (pièce du niveau 2.2), verrouillé
getent passwd maree >/dev/null ||
    useradd --non-unique --uid 0 --gid 0 --no-create-home --home-dir /home/maree \
        --shell /bin/bash --comment "maintenance" maree 2>/dev/null

# 4. Moteur
install -d -m 755 "$LIB" "$LIB/lib" "$LIB/gardes" "$LIBEXEC"
install -m 644 "$RACINE"/moteur/lib/* "$LIB/lib/"
install -m 755 "$RACINE"/moteur/bin/* /usr/local/bin/
install -o root -g mbmoteur -m 750 "$RACINE/moteur/libexec/mb-moteur" "$LIBEXEC/mb-moteur"
install -o root -g root -m 700 "$RACINE/moteur/libexec/mb-inspecter" "$LIBEXEC/mb-inspecter"
install -o root -g root -m 700 "$RACINE/moteur/generer.sh" "$LIB/generer.sh"
for g in "$RACINE"/socle/gardes/*; do
    case "$(basename "$g")" in
        _*) install -m 644 "$g" "$LIB/gardes/" ;;
        *)  install -m 755 "$g" "$LIB/gardes/" ;;
    esac
done

# 5. Contenu des niveaux : lisible par root et par le moteur seulement
rm -rf "$PARTAGE/contenu"
install -d -o root -g mbmoteur -m 750 "$PARTAGE"
cp -r "$RACINE/contenu" "$PARTAGE/contenu"
chown -R root:mbmoteur "$PARTAGE"
find "$PARTAGE" -type d -exec chmod 750 {} +
find "$PARTAGE" -type f -exec chmod 640 {} +

# 6. État du jeu (monté en volume dans le conteneur)
install -d -o root -g root -m 755 /var/lib/maree-basse
install -d -o mbmoteur -g mbmoteur -m 700 /var/lib/maree-basse/moteur

# 7. Règles sudo, vérifiées avant d'être posées
visudo -cf "$RACINE/socle/sudoers.d/maree-basse" >/dev/null
install -o root -g root -m 440 "$RACINE/socle/sudoers.d/maree-basse" /etc/sudoers.d/maree-basse

# 8. Éléments propres au conteneur
if [ "$MODE" = "--docker" ]; then
    install -m 755 "$RACINE"/socle/simulacres/* /usr/local/sbin/
    install -m 644 "$RACINE/socle/sshd_config" /etc/ssh/sshd_config
    install -m 644 "$RACINE/socle/motd" /etc/motd
    install -m 755 "$RACINE/socle/entree.sh" /usr/local/sbin/entree.sh
    install -d -m 755 /run/sshd
    : > /etc/maree-basse.conteneur
    # Apache n'est pas lancé au démarrage tant que le joueur ne l'y inscrit pas
    if [ -x /usr/sbin/apache2 ]; then update-rc.d apache2 disable >/dev/null 2>&1 || true; fi
fi
echo "installer : terminé."
