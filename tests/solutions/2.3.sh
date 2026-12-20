# Solution de référence du niveau 2.3
cd ~/flux || exit 1
diagnostic > /dev/null 2> alertes.txt
debut=$(sort alertes.txt | uniq -u | grep -o 'MB-2\.3-...')
echo "MODE COMPLET" > ordre.txt
diagnostic < ordre.txt > sortie.txt 2> /dev/null
fin=$(tail -n 1 sortie.txt | sed 's/.* : //')
valider "$debut$fin"
