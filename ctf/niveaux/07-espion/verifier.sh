#!/usr/bin/env bash
set -Eeuo pipefail
systemctl is-enabled --quiet espion.service
systemctl is-active --quiet espion.service
[[ $(stat -c '%U:%G %a' /usr/local/lib/decouverte/espion-lanceur) == "root:root 700" ]]
# Un processus de l'utilisateur espion porte le code dans sa ligne de commande.
trouve=non
while read -r pid; do
    ligne=$(tr '\0' ' ' <"/proc/$pid/cmdline" 2>/dev/null || true)
    if [[ $ligne == *"espion --code-secret=$CODE"* ]]; then
        trouve=oui
    fi
done < <(pgrep -u espion)
[[ $trouve == oui ]]
