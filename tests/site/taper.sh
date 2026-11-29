#!/usr/bin/env bash
# taper.sh : tape, depuis le compte stagiaire, des commandes lues dans un
# document qui lui est destiné (la fiche du site web, ou un ticket).
#
#   taper.sh DOCUMENT COMMANDE...   chaque COMMANDE doit être écrite telle quelle
#                                   dans DOCUMENT, sur une ligne en retrait de
#                                   quatre espaces : sinon rien n'est exécuté
#   taper.sh --solution DOCUMENT    toutes les commandes écrites après la ligne
#                                   « Solution » de DOCUMENT
#
# Les commandes sont exécutées telles quelles, à la suite, dans un même shell
# parti du dossier personnel. sudo reçoit le mot de passe du stagiaire sur son
# entrée (sudo -S) et le redemande à chaque fois (-k).
set -uo pipefail

# Appelée par les commandes tapées : elles écrivent « sudo », comme le stagiaire.
# shellcheck disable=SC2329
sudo() {
    printf '%s\n' "${MOT_DE_PASSE_STAGIAIRE:-linux}" | command sudo -S -k "$@"
}
export -f sudo

commandes=()
if [[ ${1:-} == --solution ]]; then
    document="${2:?document attendu}"
    mapfile -t commandes < <(awk 'vu && /^    [^ ]/ { sub(/^    /, ""); print } /^ Solution[[:space:]]*$/ { vu = 1 }' "$document")
else
    document="${1:?document attendu}"
    shift
    for commande in "$@"; do
        if ! grep -qxF -- "    $commande" "$document"; then
            echo "KO  commande absente de $document : $commande"
            exit 9
        fi
        commandes+=("$commande")
    done
fi
if ((${#commandes[@]} == 0)); then
    echo "KO  aucune commande à taper dans $document"
    exit 9
fi

cd "$HOME" || exit 1
script=""
for commande in "${commandes[@]}"; do
    script+="echo $(printf '%q' "\$ $commande")"$'\n'"$commande"$'\n'
done
bash -c "$script" </dev/null
