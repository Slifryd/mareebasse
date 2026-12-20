# Niveau 1.4 : environ 300 fiches. Les cachées annoncent toutes une « première
# moitié », les visibles une « seconde moitié » ; deux seulement sont vraies.
dossier="$MB_FOYER/quart/archives"
mb_rep "$MB_FOYER/quart"
if mb_comme_compte test -d "$dossier" && [ "${MB_FORCER:-0}" != 1 ]; then
    return 0
fi
c="${MB_BALISE##*-}"
graine_locale=$(mb_alea "1.4:archives" 32000)

mb_comme_compte bash -s -- "$dossier" "MB-1.4-${c:0:3}" "${c:3:3}" "$graine_locale" <<'FIN'
dossier="$1"; moitie1="$2"; moitie2="$3"; RANDOM="$4"
rm -rf "$dossier"; mkdir -p "$dossier"; chmod 750 "$dossier"; cd "$dossier" || exit 1
umask 027
voyelles=(a e i o u); consonnes=(b c d f g l m n r s t v)
debut_am=(a b c d e f g h i j k l m)
hexa() { printf '%03x' $((RANDOM % 4096)); }
syllabes() {  # syllabes <nombre> : suite prononçable
    local s="" i
    for ((i = 0; i < $1; i++)); do
        s="$s${consonnes[RANDOM % 12]}${voyelles[RANDOM % 5]}"
    done
    printf '%s' "$s"
}

# Fiches visibles : toutes commencent par une lettre de a à m
for ((n = 0; n < 240; n++)); do
    nom="${debut_am[RANDOM % 13]}$(syllabes $((RANDOM % 2 + 1)))_$(printf '%03d' "$n").txt"
    echo "Seconde moitié de la balise : $(hexa)" > "$nom"
done
# ... sauf une
echo "Seconde moitié de la balise : $moitie2" > "r$(syllabes 2)_$(printf '%03d' $((RANDOM % 240))).txt"
# Quelques répertoires visibles, eux aussi entre a et m
for d in annee_2011 bordereaux doubles; do
    mkdir "$d"; echo "Rien ici." > "$d/vide.txt"
done

# Fiches cachées : aucune ne fait cinq caractères en finissant par p
for ((n = 0; n < 60; n++)); do
    nom=".$(syllabes $((RANDOM % 3 + 1)))"
    case "$nom" in .???p) nom="${nom%p}s" ;; esac
    [ -e "$nom" ] && nom="$nom$n"
    echo "Première moitié de la balise : MB-1.4-$(hexa)" > "$nom"
done
# Leurres proches : bonne fin mais mauvaise longueur, bonne longueur mais mauvaise fin
for nom in .cap .top .galop .scalp .drap1 .stop.txt .cale .rade .camps .loupe; do
    echo "Première moitié de la balise : MB-1.4-$(hexa)" > "$nom"
done
# La vraie fiche, et le répertoire qui répond au même signalement
echo "Première moitié de la balise : $moitie1" > .quip
mkdir .jeep
echo "Première moitié de la balise : MB-1.4-$(hexa)" > .jeep/fiche.txt
FIN

# Le nom de la note commence par « a » : elle ne doit pas répondre au second signalement
mb_poser "$MB_REP/fichiers/NOTE" "$dossier/a_lire_en_premier.txt"
