#!/usr/bin/env bash
set -Eeuo pipefail
[[ $(grep -c ERREUR /var/log/decouverte/serveur.log) -eq $CODE ]]
