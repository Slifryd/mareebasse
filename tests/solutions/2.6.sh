# Solution de référence du niveau 2.6
s() { echo "$MB_MDP" | sudo -k -S -p '' "$@"; }
s adduser --disabled-password --gecos "Enqueteur de la cellule" enqueteur >/dev/null
printf '%s\n' "$MB_MDP" "Basse-Mer-2026" "Basse-Mer-2026" | sudo -k -S -p '' passwd enqueteur >/dev/null 2>&1
s addgroup crise >/dev/null
s gpasswd -a quart crise >/dev/null
s gpasswd -a enqueteur crise >/dev/null
s gpasswd -A enqueteur crise >/dev/null
s deluser fantome >/dev/null
s delgroup fantomes >/dev/null 2>&1
cd /srv/cellule || exit 1
mkdir -p public groupe prive
chmod 777 public
sg crise -c 'chgrp crise groupe'
chmod 770 groupe
chmod 711 prive
echo "Pour toi seul." > prive/note-du-14-novembre.txt
chmod 644 prive/note-du-14-novembre.txt
verifier_etape 2.6
