#!/usr/bin/env bash
# Niveau 1, Cachette : un fichier caché parmi des leurres.
set -Eeuo pipefail

dossier="$MAISON/missions/01-cachette"
rm -rf "$dossier"
install -d -m 0755 -o "$COMPTE" -g "$COMPTE" "$MAISON/missions" "$dossier"

printf '%s\n' "Pain, lait, oeufs, chocolat. Aucun code ici." >"$dossier/liste-de-courses.txt"
printf '%s\n' "Penser a arroser les plantes du bureau." >"$dossier/pense-bete.txt"
printf '%s\n' "Ce fichier est bien visible : ce n'est pas lui que tu cherches." >"$dossier/lisez-moi.txt"
printf '%s\n' "Un vieux brouillon sans interet. Cherche encore." >"$dossier/.brouillon"
printf '%s\n' "Fichier de reglages. Rien a voir ici." >"$dossier/.reglages"
printf 'Bien vu ! Le code de la mission 1 est : %s\n' "$CODE" >"$dossier/.tresor.txt"

chown -R "$COMPTE:$COMPTE" "$dossier"
chmod -R u=rwX,go=rX "$dossier"
