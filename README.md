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

## Jouer à plusieurs avec un seul lien

Le mode multijoueur remplace le lancement standard. Chaque visiteur du
terminal web choisit un pseudo et reçoit son propre serveur « semaphore » :
un conteneur et deux volumes par joueur, sans rien de partagé.

```sh
docker compose -f docker-compose.multi.yml up --build -d     # ou : make multi
```

Tous les joueurs ouvrent la même adresse, `http://<adresse>:7681`. À la
première visite, chacun choisit un pseudo et un code personnel ; ce couple
lui permet de reprendre sa partie plus tard, depuis n'importe quel poste.
Le serveur d'un joueur s'arrête quand il ferme son dernier onglet et
redémarre à sa visite suivante.

| Réglage (`.env`) | Rôle | Défaut |
| --- | --- | --- |
| `MB_ADRESSE` | Adresse d'écoute du portail | `127.0.0.1` |
| `MB_CODE_ACCES` | Code commun demandé avant le pseudo | aucun |
| `MB_JOUEURS_MAX` | Nombre maximal de joueurs | 30 |
| `MB_MEMOIRE` | Mémoire maximale par joueur | `384m` |
| `MB_MONTAGE` | `oui` pour les montages réels | `non` |

| Besoin | Commande |
| --- | --- |
| Voir les joueurs | `make multi-joueurs` |
| Tout arrêter, parties conservées | `make multi-arreter` |
| Effacer toutes les parties | `make multi-purger` |

À savoir avant de l'activer :

- Le portail pilote Docker par son socket (`/var/run/docker.sock`). Ce
  conteneur a donc les pleins pouvoirs sur le Docker de la machine hôte.
  Les visiteurs n'y obtiennent jamais de shell, mais ce mode est à réserver
  à un réseau de confiance, avec `MB_CODE_ACCES` renseigné.
- L'accès SSH depuis l'extérieur n'existe pas dans ce mode : on joue par le
  navigateur. `ssh` reste utilisable à l'intérieur de son propre serveur.
- Les serveurs des joueurs n'ont pas de réseau : ils ne se voient pas entre
  eux et ne sortent pas sur Internet.
- Ne lancez pas ce mode en même temps que le lancement standard sur le
  même port web.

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
| `portail/` | Portier du mode multijoueur |
| `tests/` | Solutions de référence et parcours automatique (jamais dans l'image) |

## Dépannage

| Symptôme | Piste |
| --- | --- |
| Échec de construction à l'étape `ttyd` | Le paquet Debian est absent et le téléchargement du binaire a échoué : vérifier l'accès à github.com |
| Port déjà utilisé | Changer `MB_PORT_SSH` ou `MB_PORT_WEB` dans `.env` |
| SSH signale un changement de clé d'hôte | Normal après `docker compose down -v` : `ssh-keygen -R "[localhost]:2222"` |
| `sudo: a password is required` dans `carnet` | Le compte n'est pas un compte de jeu (groupe `joueurs`) |
| Page web blanche | Voir `docker compose exec semaphore cat /var/log/ttyd.log` |
