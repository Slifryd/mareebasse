# Solution de référence du niveau 5.3
PATH=$PATH:/usr/sbin:/sbin      # outils d'administration, hors du PATH d'un simple utilisateur
S=/srv/observatoire/scelles
a=$(fdisk -l $S/cle_solenn.img 2>/dev/null | grep -c "^$S/cle_solenn.img[0-9]")
b=$(gdisk -l $S/disque_annexe.img 2>/dev/null | grep -Ec '^ +[0-9]+ +[0-9]+ ')
c=$(ls -l /dev/zero | sed 's/.* \([0-9]*\), *\([0-9]*\) .*/\1,\2/')
d=$(debugfs -R "cat /scelle.txt" $S/cle_solenn_partition1.img 2>/dev/null)
valider 5.3 "$a-$b-$c-$d"
