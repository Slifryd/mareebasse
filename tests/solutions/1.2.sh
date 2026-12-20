# Solution de référence du niveau 1.2
echo "$MB_MDP" | sudo -k -S -p "" mandb >/dev/null 2>&1   # reconstruit l'index
apropos observatoire >/dev/null 2>&1
man 5 releves >/dev/null 2>&1
# Lecture du nœud « Scelles » ; à défaut d'info, lecture directe du fichier
texte=$(info --file=semaphore --node=Scelles --output=- 2>/dev/null) ||
    texte=$(cat /usr/local/share/info/semaphore.info)
valider "$(printf '%s\n' "$texte" | grep -o 'MB-1\.2-[0-9a-f]*' | head -n 1)"
