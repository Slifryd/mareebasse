# Marée basse — portail du mode multijoueur : un terminal web qui conduit
# chaque visiteur vers son propre conteneur de jeu.
FROM docker:27-cli
RUN apk add --no-cache ttyd bash
COPY portier.sh /usr/local/bin/portier
EXPOSE 7681
ENTRYPOINT ["ttyd", "-p", "7681", "-W", "-t", "titleFixed=Marée basse", "/usr/local/bin/portier"]
