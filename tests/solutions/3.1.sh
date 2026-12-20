# Solution de référence du niveau 3.1
pere=$(ps -o ppid= -p "$(pidof rejeu)" | tr -d ' ')
xxx=$(ps -o comm= -p "$pere" | sed 's/planif_//')
perez=$(ps -eo stat,ppid | awk '$1 ~ /^Z/ { print $2 }' | head -n 1)
yyy=$(ps -o args= -p "$perez" | sed 's/.*--canal=\([0-9a-f]*\).*/\1/')
valider "MB-3.1-$xxx$yyy"
