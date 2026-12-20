# Niveau 1.3 : jeu de piste. Les six caractères de fin de la balise sont
# répartis dans six notes ; chaque note donne le chemin de la suivante.
c="${MB_BALISE##*-}"      # les six caractères hexadécimaux

note() {  # note <numéro> <caractère> <texte de renvoi>
    printf 'NOTE %s SUR 6\nCaractère n°%s de la balise : %s\n\n%s\n' "$1" "$1" "$2" "$3"
}

# Accès au répertoire public de Solenn (compte verrouillé, jamais joué)
chmod 711 /home/skerbrat
install -d -o skerbrat -g skerbrat -m 755 /home/skerbrat/public

mb_rep "$MB_FOYER/quart"
mb_rep "$MB_FOYER/quart/piste"
mb_rep "$MB_FOYER/quart/piste/arrivee"

cat <<FIN | mb_ecrire "$MB_FOYER/quart/piste/depart.txt"
VISITE GUIDÉE DE SEMAPHORE

Sur ce système il n'y a qu'un seul arbre de répertoires, et sa racine
s'écrit / . Les disques, les réglages, les journaux, les périphériques :
tout y est rangé comme des fichiers. Quelques grands répertoires :

    /etc     la configuration          /var    ce qui grossit (journaux...)
    /home    les utilisateurs          /usr    les programmes et leur doc
    /srv     les données des services  /tmp    le temporaire
    /bin     les commandes             /dev    les périphériques

Six notes t'attendent. Chacune te donne un caractère de la balise, qui
s'écrit  MB-1.3-  suivi des six caractères dans l'ordre.

Première note, par un chemin ABSOLU (il commence à la racine) :
    /etc/observatoire/note.txt
FIN

note 1 "${c:0:1}" "La suivante, par un chemin RELATIF. Place-toi d'abord ici, dans
/etc/observatoire (commande cd), puis lis :
    ../../var/log/observatoire/note.txt
Les deux points « .. » désignent le répertoire parent." |
    mb_ecrire_sys /etc/observatoire/note.txt

note 2 "${c:1:1}" "La suivante est chez moi. Le tilde suivi d'un nom d'utilisateur désigne
son répertoire personnel, où qu'il soit :
    ~skerbrat/public/note.txt" |
    mb_ecrire_sys /var/log/observatoire/note.txt

note 3 "${c:2:1}" "Vérifie où tu es avec pwd, va dans ~skerbrat/public, puis lis :
    ../../../usr/share/doc/observatoire/note.txt
Compte les crans : public, skerbrat, home... et te voilà à la racine." |
    mb_ecrire_sys /home/skerbrat/public/note.txt

note 4 "${c:3:1}" "Un point seul « . » désigne le répertoire courant. Ce chemin est tordu
exprès, mais parfaitement valide :
    /srv/observatoire/./quai/../quai/relais/../note.txt
Lis-le de gauche à droite et tu sauras quel fichier il désigne vraiment." |
    mb_ecrire_sys /usr/share/doc/observatoire/note.txt

install -d -m 755 /srv/observatoire/quai/relais
note 5 "${c:4:1}" "La dernière est chez toi. Le tilde seul désigne ton répertoire personnel ;
« cd » sans argument t'y ramène, et « cd - » te renvoie d'où tu viens.
    ~/quart/piste/arrivee/note.txt" |
    mb_ecrire_sys /srv/observatoire/quai/note.txt

note 6 "${c:5:1}" "Fin de la piste. Assemble : MB-1.3- puis les six caractères, dans l'ordre
des notes, et dépose la balise avec valider." |
    mb_ecrire "$MB_FOYER/quart/piste/arrivee/note.txt"
