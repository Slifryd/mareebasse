# Solution de référence du niveau 3.2
cd ~/sondes || exit 1
frag() { sed -n 's/.* = //p' "$1" | head -n 1; }
./sonde_a > a.txt 2>&1 & pa=$!
./sonde_b > b.txt 2>&1 & pb=$!
nice -n 10 ./sonde_c > c.txt 2>&1 & pc=$!
sleep 2
kill -STOP $pa; sleep 1; kill -CONT $pa
kill -"$(sed -n 's/.*porte le numéro \([0-9]*\).*/\1/p' NOTE)" $pb
sleep 4
kill $pa $pb $pc 2>/dev/null
valider "MB-3.2-$(frag a.txt)$(frag b.txt)$(frag c.txt)"
