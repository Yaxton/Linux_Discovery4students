#!/usr/bin/env bash
set -Eeuo pipefail
[[ -f /etc/systemd/system/balise.service ]]
[[ $(stat -c '%U:%G %a' /usr/local/lib/decouverte/balise) == "root:root 700" ]]
# Le service ne démarre jamais tout seul.
[[ $(systemctl is-enabled balise.service 2>/dev/null || true) == static ]]
# Arrêté, il ne publie rien ; démarré, il publie le bon code.
if systemctl is-active --quiet balise.service; then
    [[ $(</run/balise/code.txt) == *"$CODE"* ]]
else
    [[ ! -e /run/balise/code.txt ]]
fi
