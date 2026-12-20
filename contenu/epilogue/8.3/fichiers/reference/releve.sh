#! /bin/bash
# Relevé de référence (niveau 8.3) : écrit les cinq lignes sur la sortie standard.
sites=""
[ -d /etc/apache2/sites-enabled ] && sites=$(ls /etc/apache2/sites-enabled 2>/dev/null | sed 's/\.conf$//' | sort | paste -sd,)
echo "date=$(date +%F)"
echo "comptes=$(awk -F: '$3 >= 1000 && $3 <= 59999' /etc/passwd | wc -l)"
echo "uid0=$(awk -F: '$3 == 0 { print $1 }' /etc/passwd | paste -sd,)"
echo "paquets=$(dpkg -l | grep -c '^ii')"
echo "sites=${sites:-aucun}"
