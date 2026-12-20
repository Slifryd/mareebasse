COMPOSE = docker compose
MONTAGE = -f docker-compose.yml -f docker-compose.montage.yml

.PHONY: multi multi-arreter multi-joueurs multi-purger construire lancer lancer-montage arreter journal test statique reinitialiser

# Construit l'image sans lancer le jeu
construire:
	$(COMPOSE) build

# Lance le jeu (lancement standard, sans privilège)
lancer:
	$(COMPOSE) up --build -d
	@echo "SSH : ssh -p 2222 -l stagiaire localhost   |   Web : http://localhost:7681"

# Lance le jeu avec les montages réels (niveaux 5.3, 5.4, 8.1)
lancer-montage:
	$(COMPOSE) $(MONTAGE) up --build -d

# Arrête le jeu ; la progression est conservée
arreter:
	$(COMPOSE) down

# Affiche le journal du conteneur
journal:
	$(COMPOSE) logs -f semaphore

# Contrôles sans Docker : syntaxe et cohérence des niveaux
statique:
	./tests/statique.sh

# Joue tous les niveaux avec les solutions de référence (le jeu doit tourner)
test:
	$(COMPOSE) exec -T semaphore rm -rf /root/tests
	$(COMPOSE) cp tests semaphore:/root/tests
	$(COMPOSE) exec -T semaphore /root/tests/parcours.sh
	$(COMPOSE) exec -T semaphore rm -rf /root/tests

# Efface tout : progression, graine, répertoires personnels
reinitialiser:
	$(COMPOSE) down -v

# --- Mode multijoueur : un lien, un serveur par joueur ---
MULTI = $(COMPOSE) -f docker-compose.multi.yml

multi:
	$(MULTI) up --build -d
	@echo "Terminal web partagé : http://<adresse>:7681"

# Arrête le portail et les serveurs des joueurs ; les parties sont conservées
multi-arreter:
	-docker stop $$(docker ps -q --filter label=maree-basse.joueur)
	$(MULTI) down

# Liste les joueurs et l'état de leur serveur
multi-joueurs:
	@docker ps -a --filter label=maree-basse.joueur --format '{{.Label "maree-basse.joueur"}}\t{{.Status}}'

# Efface TOUTES les parties : conteneurs, volumes et codes personnels
multi-purger:
	-docker rm -f $$(docker ps -aq --filter label=maree-basse.joueur)
	-docker volume rm $$(docker volume ls -q --filter label=maree-basse.joueur)
	$(MULTI) down -v
