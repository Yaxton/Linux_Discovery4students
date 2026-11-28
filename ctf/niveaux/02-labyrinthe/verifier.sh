#!/usr/bin/env bash
set -Eeuo pipefail
racine="$MAISON/missions/02-labyrinthe"
[[ $(find "$racine" -mindepth 3 -maxdepth 3 -type d | wc -l) -eq 200 ]]
mapfile -t tresors < <(find "$racine" -name tresor.txt)
[[ ${#tresors[@]} -eq 1 && $(<"${tresors[0]}") == *"$CODE"* ]]
