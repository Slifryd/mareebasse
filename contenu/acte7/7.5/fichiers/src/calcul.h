/* calcul.h : cumul des hauteurs et calcul de la surcote */
#ifndef CALCUL_H
#define CALCUL_H

typedef struct {
    long somme;   /* somme des hauteurs, en centimetres */
    int n;        /* nombre de mesures */
} cumul_t;

void cumul_ajoute(cumul_t *c, int hauteur);
int surcote(const cumul_t *c, int reference);
const char *calcul_signature(void);

#endif /* CALCUL_H */
