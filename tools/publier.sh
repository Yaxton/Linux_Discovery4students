#!/usr/bin/env bash
# publier.sh : prépare puis publie une version étiquetée du dépôt.
#
#   tools/publier.sh preparer v1   écrit l'étiquette v1 dans bootstrap.sh et dans la documentation
#   tools/publier.sh verifier v1   contrôle que tout est prêt, sans rien pousser
#   tools/publier.sh pousser v1    pose l'étiquette, pousse la branche main et l'étiquette
#
# La commande du jour J pointe sur une étiquette et non sur une branche : ce
# qui est téléchargé le jour J est exactement ce qui a été testé. Une étiquette
# publiée ne se modifie plus (règle du dépôt) : une correction passe par la
# suivante (v2), et la commande à taper change avec elle.
#
# Ordre à suivre : preparer, commit, cycle de test complet avec --publier,
# commit du rapport, verifier, puis pousser.
set -Eeuo pipefail

RACINE=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
DISTANT="${PUBLIER_DISTANT:-origin}"
FICHIERS=(bootstrap.sh README.md docs/jour-J.md docs/depannage.md)

usage() {
    sed -n '2,14p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
    exit 2
}

echec() {
    echo "KO  $*" >&2
    exit 1
}

reference_actuelle() {
    # shellcheck disable=SC2016
    sed -n 's|^ *DEPOT_REF="\${DECOUVERTE_REF:-\(.*\)}"$|\1|p' "$RACINE/bootstrap.sh"
}

preparer() {
    local etiquette="$1" ancienne
    ancienne=$(reference_actuelle)
    [[ -n $ancienne ]] || echec "Référence par défaut introuvable dans bootstrap.sh."
    if [[ $ancienne == "$etiquette" ]]; then
        echo "OK  bootstrap.sh et la documentation pointent déjà sur $etiquette."
        return 0
    fi
    (cd "$RACINE" && sed -i \
        -e "s|\(DEPOT_REF=\"\${DECOUVERTE_REF:-\)$ancienne}\"|\1$etiquette}\"|" \
        -e "s|\(raw\.githubusercontent\.com/[^/ ]*/[^/ ]*/\)$ancienne/bootstrap\.sh|\1$etiquette/bootstrap.sh|g" \
        "${FICHIERS[@]}")
    echo "OK  Référence passée de $ancienne à $etiquette dans : ${FICHIERS[*]}"
    echo "    Suite : commit, tests/run-all.sh --publier, commit du rapport, puis tools/publier.sh verifier $etiquette"
}

verifier() {
    local etiquette="$1" commit_teste autres
    cd "$RACINE"
    [[ -z $(git status --porcelain) ]] || echec "L'arbre de travail a des modifications non commitées."
    [[ $(reference_actuelle) == "$etiquette" ]] || echec "bootstrap.sh ne clone pas $etiquette par défaut : lance d'abord « preparer $etiquette »."
    if grep -ho 'raw\.githubusercontent\.com/[^ ]*' "${FICHIERS[@]}" | grep -qv "/$etiquette/bootstrap\.sh$"; then
        echec "Une commande de la documentation ne pointe pas sur $etiquette."
    fi
    echo "OK  bootstrap.sh et la documentation pointent sur $etiquette."

    # Le rapport publié doit décrire cet arbre : même commit, aux rapports près.
    grep -q '^| Résultat | [0-9]* OK, 0 KO |$' docs/rapport-tests.md || echec "docs/rapport-tests.md n'est pas un rapport sans KO."
    grep -q 'arbre de travail identique au commit : oui' docs/rapport-tests.md || echec "Le rapport publié vient d'un arbre non commité."
    # shellcheck disable=SC2016
    commit_teste=$(sed -n 's/^| Commit | `\([0-9a-f]*\)`.*/\1/p' docs/rapport-tests.md)
    git cat-file -e "$commit_teste^{commit}" 2>/dev/null || echec "Commit du rapport introuvable : $commit_teste"
    autres=$(git diff --name-only "$commit_teste" HEAD | grep -v '^docs/rapport-tests' || true)
    [[ -z $autres ]] || echec "Des fichiers ont changé depuis le commit testé ($commit_teste) : $(echo "$autres" | tr '\n' ' ')"
    echo "OK  Le rapport de tests publié (commit $commit_teste, 0 KO) décrit l'arbre à publier."

    if git rev-parse -q --verify "refs/tags/$etiquette" >/dev/null; then
        [[ $(git rev-parse "$etiquette^{commit}") == "$(git rev-parse HEAD)" ]] || echec "L'étiquette $etiquette existe déjà ici, sur un autre commit."
    fi
    if git ls-remote --exit-code --tags "$DISTANT" "refs/tags/$etiquette" >/dev/null 2>&1; then
        echec "L'étiquette $etiquette est déjà publiée : elle ne se modifie plus, passe à la suivante."
    fi
    echo "OK  L'étiquette $etiquette n'est pas encore publiée."
}

pousser() {
    local etiquette="$1"
    verifier "$etiquette"
    cd "$RACINE"
    if ! git rev-parse -q --verify "refs/tags/$etiquette" >/dev/null; then
        git tag -a "$etiquette" -m "Version $etiquette : testée, voir docs/rapport-tests.md"
    fi
    git push "$DISTANT" HEAD:refs/heads/main "refs/tags/$etiquette"
    echo "OK  Branche main et étiquette $etiquette publiées."
    echo "    Dernier contrôle : sur une VM propre, taper la commande du README telle quelle."
}

(($# == 2)) || usage
[[ $2 =~ ^v[0-9]+$ ]] || echec "Étiquette attendue : v suivi d'un nombre (v1, v2...)."
case "$1" in
    preparer) preparer "$2" ;;
    verifier) verifier "$2" ;;
    pousser) pousser "$2" ;;
    *) usage ;;
esac
