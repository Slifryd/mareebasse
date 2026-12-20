# Solution de référence du niveau 2.4
cd ~/portes || exit 1
car() { sed -n 's/^Caractères\? [0-9 et]* de la balise : //p'; }
chmod 500 porte_1
b=$(car < porte_1/suite.txt)
b="$b$(car < porte_2/passage.txt)"
chmod u+x porte_3
chmod u+r porte_3/coffre.txt
b="$b$(car < porte_3/coffre.txt)"
chmod u+x porte_3/ouvre.sh
b="$b$(cd porte_3 && ./ouvre.sh | car)"
valider "MB-2.4-$b"
