# Niveau 1.1 : mot d'accueil, consignes au nom piégeux, trois leurres.
mb_poser "$MB_REP/fichiers/LISEZ-MOI" "$MB_FOYER/LISEZ-MOI"
mb_rep "$MB_FOYER/quart"
mb_poser "$MB_REP/fichiers/consignes.txt" "$MB_FOYER/quart/Consignes de quart (à lire).txt"
# Sans guillemets, « cat Consignes de quart ... » lirait ces trois fichiers-là.
echo "Ce fichier s'appelle « Consignes », tout court. Ce n'est pas celui que tu cherches : le bon nom est plus long." |
    mb_ecrire "$MB_FOYER/quart/Consignes"
echo "Ce fichier s'appelle « de ». Si tu le lis, c'est que le shell a découpé ta ligne à chaque espace." |
    mb_ecrire "$MB_FOYER/quart/de"
echo "Ce fichier s'appelle « notes ». Rien d'utile ici." |
    mb_ecrire "$MB_FOYER/quart/notes"
