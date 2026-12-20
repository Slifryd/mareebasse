/* lire_releve : affiche un relevé brut de l'observatoire.
 * Ce programme porte le bit suid : il s'exécute avec l'identité de son
 * propriétaire, quel que soit l'utilisateur qui le lance.
 *   lire_releve <fichier>     affiche un fichier de /srv/observatoire/brut
 *   lire_releve --pause       reste en vie une minute (pour l'observer avec ps)
 */
#include <limits.h>
#include <pwd.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

#define DOSSIER "/srv/observatoire/brut/"

static const char *nom(uid_t uid)
{
    struct passwd *p = getpwuid(uid);
    return p ? p->pw_name : "?";
}

int main(int argc, char *argv[])
{
    char reel[PATH_MAX];
    char ligne[512];
    FILE *f;

    printf("identite reelle    (uid)  : %d (%s)\n", (int)getuid(), nom(getuid()));
    printf("identite effective (euid) : %d (%s)\n", (int)geteuid(), nom(geteuid()));

    if (argc != 2) {
        fprintf(stderr, "usage : %s <fichier de %s>   ou   %s --pause\n", argv[0], DOSSIER, argv[0]);
        return 1;
    }
    if (strcmp(argv[1], "--pause") == 0) {
        puts("en pause pendant 60 secondes : observe-moi avec ps -u et ps -U.");
        sleep(60);
        return 0;
    }
    /* Le chemin est résolu (liens, « .. ») avant d'être comparé au dossier
     * autorisé : un programme suid ne doit jamais faire confiance à ses arguments. */
    if (realpath(argv[1], reel) == NULL || strncmp(reel, DOSSIER, strlen(DOSSIER)) != 0) {
        fprintf(stderr, "%s : je ne lis que les fichiers de %s\n", argv[0], DOSSIER);
        return 2;
    }
    f = fopen(reel, "r");
    if (f == NULL) {
        perror(reel);
        return 3;
    }
    while (fgets(ligne, sizeof ligne, f) != NULL)
        fputs(ligne, stdout);
    fclose(f);
    return 0;
}
