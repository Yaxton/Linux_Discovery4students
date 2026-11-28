#!/usr/bin/env bash
set -Eeuo pipefail
journal=/var/log/decouverte/serveur.log
[[ -r $journal ]]
[[ $(wc -l <"$journal") -ge 5000 ]]
[[ $(grep -c ALERTE "$journal") -eq 1 ]]
alerte=$(grep ALERTE "$journal")
[[ $alerte == *"$CODE"* ]]
