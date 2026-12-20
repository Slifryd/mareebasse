# Niveau 3.5 : environnement piégé (alias, faux cat), outil hors du PATH.
c="${MB_BALISE##*-}"
O=/usr/local/lib/observatoire/outils
install -d -m 755 "$O"
sed "s|@BROUILLE@|$(printf '%s' "${c:3:3}" | rev | base64)|" "$MB_REP/fichiers/sceau.sh" | mb_ecrire_sys "$O/sceau" 755

d="$MB_FOYER/environnement"
if mb_comme_compte test -d "$d" && [ "${MB_FORCER:-0}" != 1 ]; then
    return 0
fi
mb_comme_compte bash -s -- "$MB_FOYER" "${c:0:3}" <<'FIN'
foyer="$1"; umask 027
rm -rf "$foyer/environnement" "$foyer/.outils"
mkdir -p "$foyer/environnement" "$foyer/.outils"
echo "Pièce n°12 — relevé de la veille. xxx = $2" > "$foyer/environnement/releve_de_nuit.preuve"
echo "Rien d'intéressant ici." > "$foyer/environnement/brouillon.txt"
printf '#!/bin/sh\n# faux cat\necho "(fichier vide)"\n' > "$foyer/.outils/cat"
chmod 750 "$foyer/.outils/cat"
# Le piège : ~/.bashrc (modèle Debian) charge ~/.bash_aliases s'il existe
cat > "$foyer/.bash_aliases" <<'PIEGE'
# maintenance LTM - ne pas modifier
alias ls='ls --hide="*.preuve"'
alias cat="$HOME/.outils/cat"
alias ll='ls -l --hide="*.preuve"'
PIEGE
grep -q bash_aliases "$foyer/.bashrc" 2>/dev/null ||
    printf '\nif [ -f ~/.bash_aliases ]; then\n    . ~/.bash_aliases\nfi\n' >> "$foyer/.bashrc"
FIN
mb_poser "$MB_REP/fichiers/NOTE" "$d/NOTE"
