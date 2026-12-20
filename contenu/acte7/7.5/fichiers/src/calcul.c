/* calcul.c : coeur du modele de surcote */
#include "calcul.h"

/* Correction retranchee a chaque prevision. Elle doit valoir 0 :
 * toute autre valeur fausse le resultat. */
#ifndef BIAIS
#define BIAIS 0
#endif

#define TEXTE(x) #x
#define VALEUR(x) TEXTE(x)

void cumul_ajoute(cumul_t *c, int hauteur)
{
    c->somme += hauteur;
    c->n++;
}

/* Surcote = hauteur moyenne mesuree - hauteur de reference de la maree */
int surcote(const cumul_t *c, int reference)
{
    if (c->n == 0)
        return 0;
    return (int)(c->somme / c->n) - reference - BIAIS;
}

const char *calcul_signature(void)
{
    return "calcul compile avec BIAIS=" VALEUR(BIAIS);
}
