# Solution de référence du niveau 5.2
cd ~/surface/fil || exit 1
ln -sf maillon_4 maillon_3
valider "$(grep -o 'MB-5\.2-[0-9a-f]*' depart)"
