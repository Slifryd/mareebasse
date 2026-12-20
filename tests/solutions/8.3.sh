# Solution de référence du niveau 8.3
s() { echo "$MB_MDP" | sudo -k -S -p '' "$@"; }
e=/srv/observatoire/passation
cat > ~/lundi/releve.sh <<'FIN'
#! /bin/bash
# releve.sh : relevé d'état du sémaphore, publié par le serveur web
e=/srv/observatoire/passation/etat.txt
sites=$(ls /etc/apache2/sites-enabled 2>/dev/null | sed 's/\.conf$//' | sort | paste -sd,)
{
    echo "date=$(date +%F)"
    echo "comptes=$(awk -F: '$3 >= 1000 && $3 <= 59999' /etc/passwd | wc -l)"
    echo "uid0=$(awk -F: '$3 == 0 { print $1 }' /etc/passwd | paste -sd,)"
    echo "paquets=$(dpkg -l | grep -c '^ii')"
    echo "sites=${sites:-aucun}"
} > "$e" || exit 1
chmod 644 "$e"
exit 0
FIN
chmod 755 ~/lundi/releve.sh
printf 'Au suivant.\nLe relevé est publié sur /passation/etat.txt.\nIl est refait chaque lundi à 7 h par cron.\nLe modèle se recompile avec make dans ~/modele.\nLa clé de secours est dans le coffre.\n' > $e/LISEZ-MOI.txt
chmod 644 $e/LISEZ-MOI.txt
if [ -d /etc/apache2/sites-available ]; then
    printf 'Alias /passation "/srv/observatoire/passation"\n<Directory "/srv/observatoire/passation">\n    Require all granted\n</Directory>\n' > /etc/apache2/sites-available/passation.conf
    s a2ensite passation >/dev/null
    s update-rc.d apache2 enable >/dev/null 2>&1
    s service apache2 restart >/dev/null 2>&1
    sleep 2
fi
echo "0 7 * * 1 $HOME/lundi/releve.sh" | crontab - 2>/dev/null
echo "$HOME/lundi/releve.sh" | at 23:00 2>/dev/null
verifier_etape 8.3
