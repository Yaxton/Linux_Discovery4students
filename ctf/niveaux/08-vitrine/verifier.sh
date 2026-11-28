#!/usr/bin/env bash
set -Eeuo pipefail
systemctl is-enabled --quiet vitrine.service
systemctl is-active --quiet vitrine.service
[[ $(stat -c '%U:%G %a' /srv/vitrine) == "root:vitrine 750" ]]
[[ $(stat -c '%U:%G %a' /srv/vitrine/index.html) == "root:vitrine 640" ]]
# Sans proxy : la page est sur cette machine, même si root en a un dans son environnement.
page=$(curl -s --noproxy '*' --max-time 5 http://localhost:8080)
[[ $page == *"$CODE"* ]]
# Le stagiaire n'atteint pas le fichier lui-même.
if env -u CODE runuser -u "$COMPTE" -- cat /srv/vitrine/index.html >/dev/null 2>&1; then
    exit 1
fi
