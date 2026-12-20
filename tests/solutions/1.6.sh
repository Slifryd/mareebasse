# Solution de référence du niveau 1.6
cd ~/quart/casier || exit 1
script -q -c 'echo enregistrement en cours' session.log >/dev/null
mkdir -p dossier/pieces/2026/11/14 dossier/pieces/2026/11/15
cp -r ~/quart/depot dossier/copie_depot
mv brouillon.txt dossier/pieces/2026/11/14/rapport.txt
rmdir vide
rm -r a_detruire
touch dossier/temoin registre
du -s /var/spool/observatoire/* | sort -n | tail -n 1 | sed 's|.*/||' > dossier/coupable.txt
sed -n 's/^.* \(sd[a-z]1\)$/\/dev\/\1/p' dmesg_extrait.txt > dossier/cle.txt
verifier_etape 1.6
