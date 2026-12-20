# Solution de référence du niveau 3.6
cle=$(sed -n 's/^export REJEU_CLE=//p' ~ltm/.bash_history)
nombre=$(expr $(wc -l < /etc/shells) + $(wc -l < ~ltm/.bash_history) + $(grep '^ltm:' /etc/passwd | cut -d: -f3))
shell=$(basename "$(grep '^ltm:' /etc/passwd | cut -d: -f7)")
valider 3.6 "$cle-$nombre-$shell"
