# Niveau 2.2 : la balise se lit dans /etc/passwd (commentaire du second
# compte d'UID 0) et dans /etc/group (groupe qui réunit maree et ltm).
c="${MB_BALISE##*-}"
usermod -c "maintenance,ref ${c:0:3},," maree >/dev/null 2>&1

# Groupes acces-xxx : un seul réunit maree et ltm. Les anciens sont retirés
# pour que la préparation puisse être rejouée.
for g in $(getent group | cut -d: -f1 | grep '^acces-'); do groupdel "$g"; done
groupe() {  # groupe <nom> <membres>
    groupadd "$1"
    gpasswd -M "$2" "$1" >/dev/null
}
groupe "acces-$(mb_hex 3 "2.2:a")" "avasseur,ltm"
groupe "acces-$(mb_hex 3 "2.2:b")" "maree,imahe"
groupe "acces-${c:3:3}" "maree,ltm"
groupe "acces-$(mb_hex 3 "2.2:c")" "skerbrat,imahe,avasseur"
groupe "acces-$(mb_hex 3 "2.2:d")" "ltm"

mb_ecrire_sys /var/mail/quart 660 < "$MB_REP/fichiers/courriel"
chown quart:mail /var/mail/quart

mb_rep "$MB_FOYER/identites"
mb_poser "$MB_REP/fichiers/NOTE" "$MB_FOYER/identites/NOTE"
