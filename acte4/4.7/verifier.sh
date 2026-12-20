# Niveau 4.7 : de faux processus sont lancés, dont un faux shell de connexion ;
# l'alias mesprocessus doit montrer les uns et taire l'autre.
mb_essais() {
    local essai
    essai='sleep 301 & a=$!; sleep 302 & b=$!; bash -c "exec -a -bash sleep 303" & l=$!; sleep 1; '
    essai="$essai"'s=$(bash -ic mesprocessus 2>/dev/null); kill $a $b $l 2>/dev/null; '
    essai="$essai"'vu() { printf "%s\n" "$s" | sed "s/^ *//" | cut -d" " -f1 | grep -qx "$1"; }; '
    essai="$essai"'vu $a && vu $b && ! vu $l && echo conforme'
    echo conforme | mb_cas mesprocessus 0 libre "$essai"
    echo 1 | mb_cas toutcouper-existe 0 libre 'bash -ic "alias toutcouper" 2>/dev/null | grep -c kill'
}
