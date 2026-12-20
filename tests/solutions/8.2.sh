# Solution de référence du niveau 8.2
s() { echo "$MB_MDP" | sudo -k -S -p '' "$@"; }
P=/srv/observatoire/passation/paquets
s dpkg -i $P/libjulius_1.0_*.deb $P/libjulius-dev_1.0_*.deb >/dev/null 2>&1
command -v mandb >/dev/null && s mandb >/dev/null 2>&1
page=/usr/share/man/man3/julius_decale.3.gz
if [ -f $page ]; then
    k=$(zcat $page | sed -n '/^\.B [0-9]/s/^\.B //p')
else        # système qui n'installe pas les pages de manuel : on lit celle du paquet
    k=$(dpkg-deb --fsys-tarfile $P/libjulius-dev_1.0_*.deb | tar -xO ./usr/share/man/man3/julius_decale.3.gz | zcat | sed -n '/^\.B [0-9]/s/^\.B //p')
fi
cd ~/passation || exit 1
cat > makefile <<'FIN'
CFLAGS = -Wall

bin/chiffre : build/chiffre.o
	gcc build/chiffre.o -ljulius -o bin/chiffre

build/chiffre.o : src/chiffre.c
	gcc $(CFLAGS) -c src/chiffre.c -o build/chiffre.o

clean :
	rm -f build/*.o bin/chiffre
FIN
make >/dev/null
bin/chiffre "$k" < consignes.txt > message.chiffre
verifier_etape 8.2
