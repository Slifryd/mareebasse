# Niveau 2.3 : la commande diagnostic est un simple relais vers le moteur.
cat <<'FIN' | mb_ecrire_sys /usr/local/bin/diagnostic 755
#!/bin/bash
# diagnostic : interroge les capteurs de l'observatoire.
exec sudo -n -u mbmoteur /usr/local/libexec/maree-basse/mb-moteur decor diagnostic
FIN
mb_rep "$MB_FOYER/flux"
mb_poser "$MB_REP/fichiers/NOTE" "$MB_FOYER/flux/NOTE"
