# Solution de référence du niveau 1.5
cd ~/quart/machines || exit 1
debut=$(ls -l | sed -n 's/^p.* canal_//p')
fin=$(ls -l | sed -n 's/^l.*cible_//p')
valider "MB-1.5-$debut$fin"
