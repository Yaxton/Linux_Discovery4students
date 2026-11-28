#!/usr/bin/env bash
set -Eeuo pipefail
# Ces fichiers sont au stagiaire : on ne lit qu'un fichier ordinaire, sans suivre
# de lien, et quelques lignes au plus (un tube nommé bloquerait la lecture).
racine="$MAISON/missions/02-labyrinthe"
[[ -d $racine && ! -L $racine ]]
[[ $(find "$racine" -mindepth 3 -maxdepth 3 -type d | wc -l) -eq 200 ]]
mapfile -t tresors < <(find "$racine" -name tresor.txt)
[[ ${#tresors[@]} -eq 1 && -f ${tresors[0]} && ! -L ${tresors[0]} ]]
contenu=$(head -c 2048 -- "${tresors[0]}")
[[ $contenu == *"$CODE"* ]]
# Le stagiaire lui-même doit pouvoir le trouver avec find, comme la mission le
# demande, et le lire (il a pu se retirer des droits : find échoue alors).
trouve=$(env -u CODE runuser -u "$COMPTE" -- find "$racine" -name tresor.txt)
[[ $trouve == "${tresors[0]}" ]]
env -u CODE runuser -u "$COMPTE" -- test -r "${tresors[0]}"
