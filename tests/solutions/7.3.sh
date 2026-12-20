# Solution de référence du niveau 7.3
s() { echo "$MB_MDP" | sudo -k -S -p '' "$@"; }
conf=/etc/apache2/sites-available/previsions.conf
sed 's|DocumentRoot /var/www/prevision$|DocumentRoot /var/www/previsions|; s|publication_archive"|publication_archives"|' $conf > ~/service/corrige.conf
cat ~/service/corrige.conf > $conf
s a2ensite previsions >/dev/null
s service apache2 restart >/dev/null 2>&1
s update-rc.d apache2 enable >/dev/null 2>&1
sleep 2
xxx=$(curl -s http://localhost/ | grep -o 'MB-7\.3-...' | sed 's/MB-7\.3-//')
yyy=$(curl -s http://localhost/archives/scelle.txt | sed 's/.* : //')
valider "MB-7.3-$xxx$yyy"
