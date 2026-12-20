# Solution de référence du niveau 1.4
cd ~/quart/archives || exit 1
for f in .???p; do
    [ -f "$f" ] && debut=$(sed 's/.* : //' "$f")
done
fin=$(sed 's/.* : //' [!a-m]*)
valider "$debut$fin"
