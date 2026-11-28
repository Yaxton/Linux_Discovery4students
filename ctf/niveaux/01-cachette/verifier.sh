#!/usr/bin/env bash
set -Eeuo pipefail
# Ces fichiers sont au stagiaire : on ne lit qu'un fichier ordinaire, sans suivre
# de lien, et quelques lignes au plus (un tube nommé bloquerait la lecture).
fichier="$MAISON/missions/01-cachette/.tresor.txt"
[[ -f $fichier && ! -L $fichier ]]
contenu=$(head -c 2048 -- "$fichier")
[[ $contenu == *"$CODE"* ]]
[[ -e $MAISON/missions/01-cachette/.brouillon ]]
# Le stagiaire lui-même doit pouvoir le lire (il a pu se retirer des droits).
env -u CODE runuser -u "$COMPTE" -- test -r "$fichier"
