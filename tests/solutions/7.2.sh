# Solution de référence du niveau 7.2
PATH=$PATH:/usr/sbin:/sbin
mkdir -p ~/archives/travail && cd ~/archives/travail || exit 1
tar -tzf /srv/observatoire/archives/nuit_du_14.tar.gz >/dev/null
tar -xzf /srv/observatoire/archives/nuit_du_14.tar.gz
cd pieces && tar -xjf lot.tar.bz2 && unzip -qo lot.zip
[ -f courrier.uu ] && uudecode courrier.uu
for f in mesures.txt.Z mesures.txt.gz; do [ -f "$f" ] && gunzip -f "$f"; done
xxx=$(grep -o 'MB-7\.2-...' mesures.txt | sed 's/MB-7\.2-//')
e2fsck -n cle.img >/dev/null 2>&1
yyy=$(debugfs -R "cat /scelle.txt" cle.img 2>/dev/null | sed 's/.* : //')
valider "MB-7.2-$xxx$yyy"
