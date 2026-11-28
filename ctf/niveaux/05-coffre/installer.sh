#!/usr/bin/env bash
# Niveau 5, Coffre : un fichier de root, lisible seulement par sudo.
set -Eeuo pipefail

install -d -m 0755 -o root -g root /srv/coffre
printf '%s\n' "Ce coffre appartient à root, l'administrateur de la machine." \
    "Seul root peut lire le fichier code-secret.txt." >/srv/coffre/lisez-moi.txt
chmod 0644 /srv/coffre/lisez-moi.txt
printf 'Coffre ouvert ! Le code de la mission 5 est : %s\n' "$CODE" >/srv/coffre/code-secret.txt
chown root:root /srv/coffre/code-secret.txt /srv/coffre/lisez-moi.txt
chmod 0600 /srv/coffre/code-secret.txt
