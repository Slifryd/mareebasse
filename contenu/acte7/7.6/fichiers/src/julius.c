/* julius.c : chiffre par decalage */
#include "julius.h"

void julius_decale(char *texte, int decalage)
{
    int d = ((decalage % 26) + 26) % 26;
    char *p;

    for (p = texte; *p != '\0'; p++) {
        if (*p >= 'a' && *p <= 'z')
            *p = (char)('a' + (*p - 'a' - d + 26) % 26);
        else if (*p >= 'A' && *p <= 'Z')
            *p = (char)('A' + (*p - 'A' - d + 26) % 26);
    }
}
