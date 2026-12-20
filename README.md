# Marée basse

Jeu d'enquête en ligne de commande pour apprendre le shell Linux.
État actuel : **lots 1 à 3** (socle Docker, moteur de jeu, prologue, acte 1 et son quart libre : 9 niveaux).
Les actes 2 à 7 et l'épilogue arrivent dans les lots suivants.

## Lancer le jeu

Prérequis : Docker avec le greffon Compose.

```sh
docker compose up --build -d
```

La première construction télécharge l'image Debian et les paquets : comptez
plusieurs minutes. Ensuite, deux accès au choix :

| Accès | Commande ou adresse |
| --- | --- |
| Terminal | `ssh -p 2222 -l stagiaire localhost` |
| Navigateur | http://localhost:7681 |

Premier compte : `stagiaire`, mot de passe `premierquart`.
Une fois connecté, tapez `carnet`.

## Commandes du jeu

| Commande | Rôle |
| --- | --- |
| `carnet` | Avancement et objectif du niveau en cours |
| `valider <balise>` | Dépose la balise d'un niveau |
| `indice` | Indice suivant (trois paliers) |
| `aide [sujet]` | Fiches réflexes de `~/memo` |
| `verifier_etape` | Teste un script ou une configuration sur plusieurs cas |

## Arrêter, reprendre, recommencer

| Besoin | Commande |
| --- | --- |
| Pause | `docker compose stop` puis `docker compose start` |
| Arrêt (progression conservée) | `docker compose down` |
| Tout effacer | `docker compose down -v` |
| Voir le journal du conteneur | `docker compose logs semaphore` |

Les ports et l'adresse d'écoute se règlent dans un fichier `.env` (voir `.env.exemple`).

## Jouer depuis un autre poste

Par défaut, le jeu n'écoute que sur la machine qui l'héberge. Pour y accéder
depuis le réseau, indiquez l'adresse de cette machine dans `.env` :

```sh
MB_ADRESSE=192.168.1.50
MB_PORT_SSH=2223
```

puis `ssh -p 2223 -l stagiaire 192.168.1.50` ou `http://192.168.1.50:7681`.
Le mot de passe du premier compte est public et le terminal web n'est pas
chiffré : à réserver à un réseau de confiance, jamais à Internet.

## Montages réels (facultatif)

Les niveaux 5.3, 5.4 et 8.1 montent des images disque. Sans option, ils se
jouent dans une variante sans montage. Pour les montages réels :

```sh
docker compose -f docker-compose.yml -f docker-compose.montage.yml up --build -d
```

## Tests

```sh
./tests/statique.sh   # sans Docker : syntaxe et cohérence des niveaux
make test             # jeu lancé : rejoue chaque niveau avec sa solution
```

## Organisation du dépôt

| Répertoire | Contenu |
| --- | --- |
| `socle/` | Comptes, règles sudo, gardes, script d'entrée du conteneur |
| `moteur/` | Commandes du jeu, exécutant `mb-moteur`, inspecteur, génération |
| `contenu/` | Un répertoire par niveau : objectif, indices, préparation, vérification |
| `tests/` | Solutions de référence et parcours automatique (jamais dans l'image) |

## Dépannage

| Symptôme | Piste |
| --- | --- |
| Échec de construction à l'étape `ttyd` | Le paquet Debian est absent et le téléchargement du binaire a échoué : vérifier l'accès à github.com |
| Port déjà utilisé | Changer `MB_PORT_SSH` ou `MB_PORT_WEB` dans `.env` |
| SSH signale un changement de clé d'hôte | Normal après `docker compose down -v` : `ssh-keygen -R "[localhost]:2222"` |
| `sudo: a password is required` dans `carnet` | Le compte n'est pas un compte de jeu (groupe `joueurs`) |
| Page web blanche | Voir `docker compose exec semaphore cat /var/log/ttyd.log` |
