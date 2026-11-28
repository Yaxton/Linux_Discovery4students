#!/usr/bin/env bash
set -Eeuo pipefail
fichier=/srv/coffre/code-secret.txt
[[ $(stat -c '%U:%G %a' "$fichier") == "root:root 600" ]]
[[ $(<"$fichier") == *"$CODE"* ]]
# Le stagiaire ne lit pas le fichier directement, mais y arrive par sudo.
if runuser -u "$COMPTE" -- cat "$fichier" >/dev/null 2>&1; then
    exit 1
fi
contenu=$(runuser -u "$COMPTE" -- sudo -n cat "$fichier")
[[ $contenu == *"$CODE"* ]]
