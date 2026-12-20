# Solution de référence du niveau 4.7
cat >> ~/.bash_aliases <<'FIN'
alias mesprocessus='ps -u $USER -o pid,args | grep -Ev "^ *[0-9]+ -"'
alias toutcouper='kill $(ps -u $USER -o pid,args | grep -Ev "^ *[0-9]+ -" | grep -Eo "^ *[0-9]+")'
FIN
verifier_etape 4.7
