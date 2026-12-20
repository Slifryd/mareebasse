# Solution de référence du niveau 2.1 (sans éditeur interactif : mêmes effets)
cd ~/rapport || exit 1
f=rapport_incident.txt
signature=$(head -n 1 "$f")
{
    tail -n +2 "$f" | uniq | sed 's/tempette/tempête/g' |
        sed -e '/INSERER ICI/{r paragraphe_manquant.txt' -e 'd}'
    echo "$signature"
} > "$f.nouveau"
mv "$f.nouveau" "$f"
cp "$f" rapport_final.txt
echo "Relu par quart" >> annotations.txt
verifier_etape 2.1
