# Niveau 3.6 : historique du prestataire, .plan de Solenn, réponse calculée.
c="${MB_BALISE##*-}"
chmod 755 /home/ltm; chmod 711 /home/skerbrat
cat > /home/ltm/.bash_history <<FIN
ssh ltm@semaphore
date
who
sudo -l
cat /etc/passwd | grep -c bash
su maree
ls -la /srv/observatoire/releves
export REJEU_CLE=${c:0:4}
export REJEU_SOURCE=/srv/observatoire/releves/2026-10-31.dat
crontab -l
crontab -e
ps -ef | grep rejeu
tail -f /var/log/observatoire/rejeu.log
usermod -L skerbrat
vi /srv/observatoire/modele/makefile
make -C /srv/observatoire/modele
echo "at 03:00 tomorrow" > /dev/null
at 03:00 tomorrow < /home/ltm/.menage
history -c
exit
FIN
printf '# fichier de démarrage du C shell\nset prompt = "ltm> "\nalias ll ls -l\n' > /home/ltm/.cshrc
chown ltm:ltm /home/ltm/.bash_history /home/ltm/.cshrc; chmod 644 /home/ltm/.bash_history /home/ltm/.cshrc

cat > /home/skerbrat/.plan <<'FIN'
14 novembre, 18 h 40. Les mesures de MG-0412-NO sont celles du 31 octobre.
Je garde une trace de tout. Si je ne suis plus là pour l'expliquer :

  NOMBRE = (nombre de lignes de /etc/shells)
         + (nombre de lignes de l'historique de ltm)
         + (UID du compte ltm)

Ce nombre ne s'invente pas : il se calcule sur CETTE machine.     — S.
FIN
chown skerbrat:skerbrat /home/skerbrat/.plan; chmod 644 /home/skerbrat/.plan

# (ni le nombre de comptes ni rien de ce que le joueur modifie : la réponse
# est figée au démarrage)
nombre=$(( $(wc -l < /etc/shells) + $(wc -l < /home/ltm/.bash_history) + $(id -u ltm) ))
shell=$(basename "$(getent passwd ltm | cut -d: -f7)")
mb_attendu "${c:0:4}-$nombre-$shell"

mb_rep "$MB_FOYER/historique"
mb_poser "$MB_REP/fichiers/NOTE" "$MB_FOYER/historique/NOTE"
