/* chiffre.c : chiffre l'entree standard avec la librairie julius
 *   chiffre <decalage> < texte clair
 * Chiffrer, c'est decaler dans l'autre sens.
 */
#include <stdio.h>
#include <stdlib.h>
#include <julius.h>

int main(int argc, char *argv[])
{
    char ligne[1024];

    if (argc != 2) {
        fprintf(stderr, "usage : %s <decalage> < texte clair\n", argv[0]);
        return 1;
    }
    while (fgets(ligne, sizeof ligne, stdin) != NULL) {
        julius_decale(ligne, -atoi(argv[1]));
        fputs(ligne, stdout);
    }
    return 0;
}
