#!/usr/bin/env bash
set -Eeuo pipefail
fichier=/srv/coffre/code-secret.txt
[[ $(stat -c '%U:%G %a' "$fichier") == "root:root 600" ]]
[[ $(<"$fichier") == *"$CODE"* ]]
# Le stagiaire ne lit pas le fichier directement, mais y arrive par sudo.
# « env -u CODE » : le code ne doit pas figurer dans l'environnement d'un
# processus qui lui appartient, il pourrait l'y lire.
if env -u CODE runuser -u "$COMPTE" -- cat "$fichier" >/dev/null 2>&1; then
    exit 1
fi
contenu=$(env -u CODE runuser -u "$COMPTE" -- sudo -n cat "$fichier")
[[ $contenu == *"$CODE"* ]]
