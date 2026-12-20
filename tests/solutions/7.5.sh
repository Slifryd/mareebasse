# Solution de référence du niveau 7.5
cd ~/modele || exit 1
grep -q CALCUL_H calcul.h || { printf '#ifndef CALCUL_H\n#define CALCUL_H\n'; cat calcul.h; printf '#endif\n'; } > calcul.h.nouveau && mv calcul.h.nouveau calcul.h
cat > makefile <<'FIN'
# makefile du modele houle, remis en etat
CFLAGS = -Wall

houle : houle.o calcul.o trace.o
	gcc houle.o calcul.o trace.o -o houle

houle.o : houle.c calcul.h trace.h
	gcc $(CFLAGS) -c houle.c -o houle.o

calcul.o : calcul.c calcul.h
	gcc $(CFLAGS) -c calcul.c -o calcul.o

trace.o : trace.c trace.h calcul.h
	gcc $(CFLAGS) -c trace.c -o trace.o

debug : houle.c calcul.c trace.c
	gcc $(CFLAGS) -DDEBUG houle.c calcul.c trace.c -o houle_debug

clean :
	rm -f *.o houle houle_debug
FIN
verifier_etape 7.5
