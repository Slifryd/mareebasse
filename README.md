# Marée basse

Jeu d'enquête en ligne de commande pour apprendre le shell Linux.
Le joueur enquête sur la disparition de l'administratrice d'un observatoire des
marées et sur une prévision de surcote truquée. Le jeu est complet : un
prologue, sept actes et un épilogue, soit **52 niveaux** (dont deux « quarts
libres » facultatifs) pour une dizaine d'heures de jeu. Il couvre l'ensemble
du cours « Introduction au Shell Linux », sans aucune lecture hors du jeu.

| Acte | Compte | Thème |
| --- | --- | --- |
| Prologue | `stagiaire` | Prise en main, règles du jeu |
| 1. Prise de quart | `stagiaire` | Terminal, manuel, arborescence, jokers, fichiers, éditeurs |
| 2. Qui a les clés ? | `quart` | Redirections, comptes, groupes, droits |
| 3. La nuit du 14 | `veille` | Processus, signaux, tubes, environnement, historique |
| 4. Signaux faibles | `analyste` | Expressions régulières, grep, find, filtres, bits spéciaux |
| 5. Sous la surface | `legiste` | Liens, disques et systèmes de fichiers, awk, sed |
| 6. Les automates | `outilleur` | Scripts shell |
| 7. Marée haute | `astreinte` | Paquets, archives, services, cron, compilation, librairies |
| Épilogue | `permanence` | Synthèse sans filet |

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

## Mode d'emploi du joueur

1. Connecte-toi sous `stagiaire` (mot de passe `premierquart`) et tape `carnet`.
2. Chaque niveau a un objectif et, dans ton répertoire personnel, une note
   qui contient la leçon et l'exercice. Tout ce qu'il faut savoir est dans le
   jeu : notes, pages de manuel, fiches de `~/memo` (`aide`, `aide <sujet>`).
3. Un niveau se valide de deux façons, indiquées par `carnet` :
   une **balise** `MB-<niveau>-<6 caractères>` ou une réponse calculée, à
   déposer avec `valider` ; ou un travail (script, configuration) que
   `verifier_etape` essaie sur des cas tirés au hasard.
4. Bloqué ? `indice` donne trois paliers : la notion, la commande, puis un
   exemple voisin. Jamais la solution.
5. À la fin d'un acte, le jeu donne le compte et le mot de passe du suivant :
   `su - <compte>` ou une nouvelle connexion. La progression est conservée
   d'une session à l'autre.
6. `carnet --rejouer <niveau>` remet en place les fichiers d'un niveau.

Les balises et les mots de passe sont tirés au hasard à la première mise en
route : ils diffèrent d'une installation à l'autre et ne se devinent pas.

## Tests

```sh
./tests/statique.sh   # sans Docker : syntaxe et cohérence des niveaux
make test             # jeu lancé : rejoue chaque niveau avec sa solution
```

`make test` joue réellement les 52 niveaux dans le conteneur et finit donc la
partie : à lancer sur une installation d'essai, suivie de `make reinitialiser`.
Sans l'option de montage, tous les niveaux doivent passer.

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
| Le jeu met du temps à répondre après un démarrage | La préparation des 52 niveaux prend 20 à 40 secondes : attendre la ligne « prêt » de `docker compose logs semaphore` |
| Un niveau paraît abîmé | Sous le compte du niveau : `carnet --rejouer <niveau>` |
| `sudo mount` échoue aux niveaux 5.3, 5.4, 8.1 | Normal sans `docker-compose.montage.yml` : la note du niveau donne la variante sans montage |
| Après `docker compose down` puis `up`, un compte créé à l'acte 2 ou un site activé a disparu | Seuls `/home` et la progression sont conservés ; les niveaux déjà validés le restent. Préférer `stop` / `start` en cours de partie |
| Mode multijoueur : « Ton serveur ne répond pas » | Le conteneur du joueur démarre encore ; réessayer, ou voir `docker logs mb-joueur-<pseudo>` |
| Mot de passe d'un compte perdu | `docker compose exec -u <compte précédent> semaphore carnet` le réaffiche |
