#!/usr/bin/env bash
set -Eeuo pipefail
fichier="$MAISON/missions/01-cachette/.tresor.txt"
[[ -r $fichier && $(<"$fichier") == *"$CODE"* ]]
[[ -e $MAISON/missions/01-cachette/.brouillon ]]
