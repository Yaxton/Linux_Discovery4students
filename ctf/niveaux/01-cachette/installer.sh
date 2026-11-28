#!/usr/bin/env bash
# Niveau 1, Cachette : un fichier caché parmi des leurres.
# Tout se passe dans le dossier personnel du stagiaire. Le travail est donc fait
# sous son identité : root n'y suit jamais un lien que le stagiaire aurait posé.
set -Eeuo pipefail

runuser -u "$COMPTE" -- bash -s <<'STAGIAIRE'
set -Eeuo pipefail
umask 022
missions="$MAISON/missions"
dossier="$missions/01-cachette"

# « missions » doit être un vrai dossier, pas un lien ni un fichier.
if [[ -L $missions || ! -d $missions ]]; then
    rm -rf -- "$missions"
fi
mkdir -p -- "$missions"
chmod -R u+rwX -- "$dossier" 2>/dev/null || true
rm -rf -- "$dossier"
mkdir -- "$dossier"

printf '%s\n' "Pain, lait, œufs, chocolat. Aucun code ici." >"$dossier/liste-de-courses.txt"
printf '%s\n' "Penser à arroser les plantes du bureau." >"$dossier/pense-bete.txt"
printf '%s\n' "Ce fichier est bien visible : ce n'est pas lui que tu cherches." >"$dossier/lisez-moi.txt"
printf '%s\n' "Un vieux brouillon sans intérêt. Cherche encore." >"$dossier/.brouillon"
printf '%s\n' "Fichier de réglages. Rien à voir ici." >"$dossier/.reglages"
printf 'Bien vu ! Le code de la mission 1 est : %s\n' "$CODE" >"$dossier/.tresor.txt"

chmod 0755 "$missions"
chmod -R u=rwX,go=rX "$dossier"
STAGIAIRE
