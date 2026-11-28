#!/usr/bin/env bash
# solve.sh : résout le CTF comme le ferait le stagiaire, avec les seules
# commandes données par le troisième indice de chaque mission.
#
# À lancer sur la cible, depuis le compte stagiaire. Pour chaque mission :
# exécute telles quelles les commandes de l'indice 3 (les lignes en retrait de
# quatre espaces), extrait le code de ce qu'elles affichent, puis le valide.
# Les codes sont masqués dans ce que ce script affiche.
set -uo pipefail

NIVEAUX=/usr/local/share/decouverte/niveaux
ETAT=/var/lib/decouverte/etat
MOTIF_CODE='\b[a-z]{3,10}-[a-z]{3,10}-[a-z]{3,10}\b'

niveau_en_cours() {
    cat "$ETAT/niveau"
}

masquer() {
    sed -E "s/$MOTIF_CODE/<code masqué>/g"
}

cd "$HOME" || exit 1
for dossier in "$NIVEAUX"/[0-9][0-9]-*/; do
    nom=$(basename "$dossier")
    numero=$((10#${nom%%-*}))
    if (($(niveau_en_cours) > numero)); then
        echo "--  mission $numero ($nom) : déjà validée"
        continue
    fi
    if (($(niveau_en_cours) != numero)); then
        echo "KO  mission $numero ($nom) : la mission en cours est la $(niveau_en_cours)"
        exit 1
    fi

    commandes=$(awk 'BEGIN { n = 1 } /^---[[:space:]]*$/ { n++; next } n == 3 && /^    [^ ]/ { sub(/^    /, ""); print }' "$dossier/indices.txt")
    if [[ -z $commandes ]]; then
        echo "KO  mission $numero ($nom) : l'indice 3 ne donne aucune commande"
        exit 1
    fi
    echo "=== mission $numero ($nom) : commandes de l'indice 3"
    printf '%s\n' "$commandes" | sed 's/^/    $ /' | masquer
    sortie=$(bash -c "$commandes" 2>&1)
    printf '%s\n' "$sortie" | tail -n 6 | cut -c1-160 | sed 's/^/    | /' | masquer

    if (($(niveau_en_cours) > numero)); then
        echo "OK  mission $numero : validée par la commande de l'indice elle-même"
        continue
    fi
    code=$(printf '%s\n' "$sortie" | grep -oE "$MOTIF_CODE" | tail -n 1)
    if [[ -z $code ]]; then
        # Réponse chiffrée : la dernière ligne qui ne contient qu'un nombre.
        code=$(printf '%s\n' "$sortie" | grep -E '^[[:space:]]*[0-9]+[[:space:]]*$' | tail -n 1 | tr -d '[:space:]')
    fi
    if [[ -z $code ]]; then
        echo "KO  mission $numero : aucun code dans ce que les commandes affichent"
        exit 1
    fi
    if valider "$code" >/dev/null 2>&1; then
        echo "OK  mission $numero : code trouvé puis validé"
    else
        echo "KO  mission $numero : le code extrait est refusé par valider"
        exit 1
    fi
done

# Première ligne de la progression, sans tube : head fermerait le tube avant
# la fin de progression, et le code de retour de ce script serait faux.
bilan=$(progression)
printf '%s\n' "${bilan%%$'\n'*}"
exit 0
