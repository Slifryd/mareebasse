/* trace.c : traces affichees seulement si le programme est compile avec -DDEBUG */
#include <stdio.h>
#include "trace.h"

void debug(const char *message)
{
#ifdef DEBUG
    fprintf(stderr, "DBG : %s\n", message);
#else
    (void)message;
#endif
}

void debug_cumul(const cumul_t *c)
{
#ifdef DEBUG
    fprintf(stderr, "DBG : %d mesures, somme %ld\n", c->n, c->somme);
#else
    (void)c;
#endif
}
