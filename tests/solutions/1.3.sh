# Solution de référence du niveau 1.3 : suivre la piste, relever les caractères
car() { sed -n 's/^Caractère n°[0-9] de la balise : //p' "$1"; }
b="MB-1.3-"
b="$b$(car /etc/observatoire/note.txt)"
cd /etc/observatoire && b="$b$(car ../../var/log/observatoire/note.txt)"
b="$b$(car ~skerbrat/public/note.txt)"
cd ~skerbrat/public && b="$b$(car ../../../usr/share/doc/observatoire/note.txt)"
b="$b$(car /srv/observatoire/./quai/../quai/relais/../note.txt)"
cd && b="$b$(car ~/quart/piste/arrivee/note.txt)"
valider "$b"
