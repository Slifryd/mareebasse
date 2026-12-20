# Solution de référence du niveau 4.5
L=/srv/observatoire/lots; cd ~/lots || exit 1
code=$(find $L -type f -print0 | xargs -0 grep -h 'REJEU-ACTIF' | sed 's/.*code=//')
nombre=$(find $L -type f | xargs -d '\n' grep -l -w 'maintenance' | tee liste.txt | wc -l)
valider 4.5 "$code-$nombre"
