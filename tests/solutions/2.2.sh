# Solution de référence du niveau 2.2
debut=$(awk -F: '$3 == 0 && $1 != "root" { print $5 }' /etc/passwd | sed 's/.*ref \(...\).*/\1/')
fin=$(awk -F: '$1 ~ /^acces-/ && $4 ~ /maree/ && $4 ~ /ltm/ { print $1 }' /etc/group | sed 's/acces-//')
valider "MB-2.2-$debut$fin"
