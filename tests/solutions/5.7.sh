# Solution de référence du niveau 5.7
mkdir -p ~/aplomb && cd ~/aplomb || exit 1
cat > html2csv.sed <<'FIN'
# retire les balises de tableau, une ligne par rangée, champs séparés par :
s/<\/?table[^>]*>//g
s/<tr[^>]*>//g
s/<\/tr>/\n/g
s/<\/t[dh]><t[dh]>/:/g
s/<[^>]*>//g
FIN
echo '/^# DEBUT REJEU/,/^# FIN REJEU/p' > bloc.sed
printf '%s\n' '/^# DEBUT OBSOLETE/,/^# FIN OBSOLETE/d' 's/9999/600/g' > menage.sed
printf '%s\n' 'N' 's/\n/=/' > paires.sed
verifier_etape 5.7
