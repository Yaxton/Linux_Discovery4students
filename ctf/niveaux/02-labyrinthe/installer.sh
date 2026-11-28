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

# « missions » doit être un vrai dossier du stagiaire : ni un lien, ni un
# fichier, ni le dossier d'un autre compte. Le stagiaire a pu retirer des droits
# (chmod) : étant propriétaire, il peut toujours se les rendre, du haut vers le
# bas, avant d'effacer. Ce qui ne s'efface pas quand même (un dossier créé avec
# sudo, par exemple) est mis de côté sous un autre nom.
chmod u+rwx -- "$MAISON" 2>/dev/null || true
if [[ -L $missions || ! -d $missions || ! -O $missions ]]; then
    rm -rf -- "$missions" 2>/dev/null || mv -- "$missions" "$MAISON/missions.ancien.$$"
fi
mkdir -p -- "$missions"
chmod u+rwx -- "$missions"
chmod -R u+rwX -- "$racine" 2>/dev/null || true
rm -rf -- "$racine" 2>/dev/null || mv -- "$racine" "$missions/.ancien.$$"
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
