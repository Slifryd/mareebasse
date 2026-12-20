/* julius.h : chiffre par decalage (dit « de Cesar ») */
#ifndef JULIUS_H
#define JULIUS_H

/* Recule chaque lettre de `texte` de `decalage` rangs dans l'alphabet.
 * Les autres caracteres sont laisses tels quels. */
void julius_decale(char *texte, int decalage);

#endif /* JULIUS_H */
