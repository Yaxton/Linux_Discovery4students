#!/usr/bin/env bash
# Niveau 2, Labyrinthe : un fichier unique dans 200 dossiers (5 salles, 5 couloirs, 8 portes).
set -Eeuo pipefail

racine="$MAISON/missions/02-labyrinthe"
rm -rf "$racine"
install -d -m 0755 -o "$COMPTE" -g "$COMPTE" "$MAISON/missions" "$racine"

for salle in 1 2 3 4 5; do
    for couloir in a b c d e; do
        for porte in 1 2 3 4 5 6 7 8; do
            mkdir -p "$racine/salle-$salle/couloir-$couloir/porte-$porte"
        done
    done
done

# Quelques leurres, puis le trésor dans un dossier tiré au hasard.
find "$racine" -mindepth 3 -maxdepth 3 -type d | shuf -n 15 | while read -r leurre; do
    printf '%s\n' "Une toile d'araignee. Rien d'autre ici." >"$leurre/toile.txt"
done
cachette=$(find "$racine" -mindepth 3 -maxdepth 3 -type d | shuf -n 1)
printf 'Tu as trouve le tresor du labyrinthe ! Le code de la mission 2 est : %s\n' "$CODE" >"$cachette/tresor.txt"

chown -R "$COMPTE:$COMPTE" "$racine"
chmod -R u=rwX,go=rX "$racine"
