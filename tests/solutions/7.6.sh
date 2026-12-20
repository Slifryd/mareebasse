# Solution de référence du niveau 7.6
cd ~/julius || exit 1
cat > makefile <<'FIN'
CFLAGS = -Wall -Iinclude

all : lib/libjulius.a lib/libjulius.so bin/dechiffre bin/dechiffre_statique

build/julius.o : src/julius.c include/julius.h
	gcc $(CFLAGS) -c src/julius.c -o build/julius.o

build/julius_pic.o : src/julius.c include/julius.h
	gcc $(CFLAGS) -fPIC -c src/julius.c -o build/julius_pic.o

build/dechiffre.o : src/dechiffre.c include/julius.h
	gcc $(CFLAGS) -c src/dechiffre.c -o build/dechiffre.o

lib/libjulius.a : build/julius.o
	rm -f lib/libjulius.a
	ar qs lib/libjulius.a build/julius.o

lib/libjulius.so : build/julius_pic.o
	gcc -shared build/julius_pic.o -o lib/libjulius.so

bin/dechiffre : build/dechiffre.o lib/libjulius.so
	gcc build/dechiffre.o -Llib -ljulius -o bin/dechiffre

bin/dechiffre_statique : build/dechiffre.o lib/libjulius.a
	gcc build/dechiffre.o lib/libjulius.a -o bin/dechiffre_statique

clean :
	rm -f build/*.o lib/libjulius.* bin/dechiffre bin/dechiffre_statique
FIN
verifier_etape 7.6
