# Solution de référence du niveau 3.3
J=/srv/observatoire/journaux
ligne=$(sed -n 's/.*ligne numéro \([0-9]*\).*/\1/p' ~/journaux/NOTE)
rang=$(sed -n 's/.*repère (4e champ) de la \([0-9]*\)e ligne.*/\1/p' ~/journaux/NOTE)
aa=$(head -n "$ligne" $J/releves_14nov.dat | tail -n 1 | cut -d: -f9)
bb=$(tail -n +2 $J/registre_maregraphes.txt | sort -t: -k2 -n | head -n "$rang" | tail -n 1 | cut -d: -f4)
cc=$(sort $J/liste_prestataire.txt $J/liste_alertes.txt | uniq -d | cut -d: -f2)
valider "MB-3.3-$aa$bb$cc"
