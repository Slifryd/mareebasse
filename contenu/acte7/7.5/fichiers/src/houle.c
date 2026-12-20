/* houle.c : modele de surcote de l'Observatoire de Port-Brevelle (I. Mahe)
 *   houle <station> <fichier de mesures>
 *   houle <fichier de mesures>            (station par defaut)
 * Le fichier contient une mesure par ligne :
 *   capteur;date;heure;hauteur;pression;batterie;qualite
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "calcul.h"
#include "trace.h"

#ifndef STATION_DEFAUT
#define STATION_DEFAUT "MG-0412-NO"
#endif
#define REFERENCE 500      /* hauteur de la maree astronomique, en cm */
#define TAILLE_LIGNE 256

int main(int argc, char *argv[])
{
    const char *station = STATION_DEFAUT;
    const char *chemin;
    char ligne[TAILLE_LIGNE];
    cumul_t cumul = { 0, 0 };
    FILE *f;

    if (argc == 2) {
        chemin = argv[1];
    } else if (argc == 3) {
        station = argv[1];
        chemin = argv[2];
    } else {
        fprintf(stderr, "usage : %s [<station>] <fichier de mesures>\n", argv[0]);
        return 1;
    }
    debug(calcul_signature());

    f = fopen(chemin, "r");
    if (f == NULL) {
        perror(chemin);
        return 1;
    }
    while (fgets(ligne, sizeof ligne, f) != NULL) {
        char *capteur = strtok(ligne, ";");
        char *champ = NULL;
        int i;
        if (capteur == NULL || strcmp(capteur, station) != 0)
            continue;
        for (i = 0; i < 3; i++)          /* date, heure, hauteur */
            champ = strtok(NULL, ";");
        if (champ != NULL)
            cumul_ajoute(&cumul, atoi(champ));
    }
    fclose(f);
    debug_cumul(&cumul);

    if (cumul.n == 0) {
        fprintf(stderr, "%s : aucune mesure pour la station %s\n", argv[0], station);
        return 2;
    }
    printf("surcote prevue a %s : %d cm\n", station, surcote(&cumul, REFERENCE));
    return 0;
}
