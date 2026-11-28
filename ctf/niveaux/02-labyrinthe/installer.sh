#!/usr/bin/env bash
# Niveau 2, Labyrinthe : un fichier unique dans 200 dossiers (5 salles, 5 couloirs, 8 portes).
# Tout se passe dans le dossier personnel du stagiaire. Le travail est donc fait
# sous son identité : root n'y suit jamais un lien que le stagiaire aurait posé.
set -Eeuo pipefail

runuser -u "$COMPTE" -- bash -s <<'STAGIAIRE'
set -Eeuo pipefail
umask 022
missions="$MAISON/missions"
racine="$missions/02-labyrinthe"

# « missions » doit être un vrai dossier, pas un lien ni un fichier.
if [[ -L $missions || ! -d $missions ]]; then
    rm -rf -- "$missions"
fi
mkdir -p -- "$missions"
chmod -R u+rwX -- "$racine" 2>/dev/null || true
rm -rf -- "$racine"
mkdir -- "$racine"

for salle in 1 2 3 4 5; do
    for couloir in a b c d e; do
        for porte in 1 2 3 4 5 6 7 8; do
            mkdir -p "$racine/salle-$salle/couloir-$couloir/porte-$porte"
        done
    done
done

# Quelques leurres, puis le trésor dans un dossier tiré au hasard.
find "$racine" -mindepth 3 -maxdepth 3 -type d | shuf -n 15 | while read -r leurre; do
    printf '%s\n' "Une toile d'araignée. Rien d'autre ici." >"$leurre/toile.txt"
done
cachette=$(find "$racine" -mindepth 3 -maxdepth 3 -type d | shuf -n 1)
# Deux lignes : sur une seule, le code serait coupé au bord de la fenêtre.
printf 'Tu as trouvé le trésor du labyrinthe !\nLe code de la mission 2 est : %s\n' "$CODE" >"$cachette/tresor.txt"

chmod 0755 "$missions"
chmod -R u=rwX,go=rX "$racine"
STAGIAIRE
