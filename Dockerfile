# Marée basse — image du serveur « semaphore »
FROM debian:12-slim

ENV DEBIAN_FRONTEND=noninteractive

# 1. L'image « slim » exclut pages de manuel et traductions : on lève
#    l'exclusion, puis on réinstalle les paquets de base pour les récupérer.
RUN grep -l 'path-exclude' /etc/dpkg/dpkg.cfg.d/* 2>/dev/null | xargs -r rm -f \
 && apt-get update \
 && apt-get install -y --reinstall $(dpkg-query -W -f='${Package} ') \
 && rm -rf /var/lib/apt/lists/*

# 2. Paquets du cours
COPY socle/paquets.txt /tmp/paquets.txt
RUN apt-get update \
 && apt-get install -y --no-install-recommends $(grep -v '^#' /tmp/paquets.txt) \
 && rm -rf /var/lib/apt/lists/* /tmp/paquets.txt

# 3. Terminal web : paquet Debian s'il existe, sinon binaire officiel du projet.
#    TTYD_SHA256 peut être renseigné pour contrôler l'empreinte du binaire.
ARG TTYD_VERSION=1.7.7
ARG TTYD_SHA256=""
RUN apt-get update \
 && if apt-get install -y --no-install-recommends ttyd; then \
        echo "ttyd : paquet Debian"; \
    else \
        arch="$(uname -m)" \
        && curl -fsSL -o /usr/local/bin/ttyd \
           "https://github.com/tsl0922/ttyd/releases/download/${TTYD_VERSION}/ttyd.${arch}" \
        && if [ -n "$TTYD_SHA256" ]; then echo "${TTYD_SHA256}  /usr/local/bin/ttyd" | sha256sum -c -; fi \
        && chmod 755 /usr/local/bin/ttyd; \
    fi \
 && rm -rf /var/lib/apt/lists/*

# 4. Locale française
RUN sed -i 's/^# *fr_FR.UTF-8 UTF-8/fr_FR.UTF-8 UTF-8/' /etc/locale.gen \
 && locale-gen \
 && update-locale LANG=fr_FR.UTF-8
ENV LANG=fr_FR.UTF-8

# 5. Le jeu : comptes, moteur, contenu, règles sudo
COPY socle /opt/maree-basse/socle
COPY moteur /opt/maree-basse/moteur
COPY contenu /opt/maree-basse/contenu
RUN bash /opt/maree-basse/socle/installer.sh /opt/maree-basse --docker \
 && rm -rf /opt/maree-basse

VOLUME ["/var/lib/maree-basse", "/home"]
EXPOSE 22 7681
ENTRYPOINT ["/usr/local/sbin/entree.sh"]
