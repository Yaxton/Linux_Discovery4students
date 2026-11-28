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
# Ordre à suivre : preparer, commit, un cycle complet avec --publier sur chaque
# base de test, commit des rapports, verifier, puis pousser.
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

# S'arrête si l'étiquette est déjà publiée, ou si le dépôt distant ne répond
# pas : dans le doute, on ne publie pas.
exiger_etiquette_non_publiee() {
    local etiquette="$1" code=0
    git -C "$RACINE" ls-remote --exit-code --tags "$DISTANT" "refs/tags/$etiquette" >/dev/null 2>&1 || code=$?
    case "$code" in
        0) echec "L'étiquette $etiquette est déjà publiée : elle ne se modifie plus, passe à la suivante." ;;
        2) ;;
        *) echec "Le dépôt distant « $DISTANT » ne répond pas (code $code) : impossible de savoir si $etiquette est déjà publiée." ;;
    esac
}

preparer() {
    local etiquette="$1" ancienne
    if git -C "$RACINE" rev-parse -q --verify "refs/tags/$etiquette" >/dev/null; then
        echec "L'étiquette $etiquette existe déjà dans ce dépôt : passe à la suivante."
    fi
    exiger_etiquette_non_publiee "$etiquette"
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
    echo "    Suite : commit, tests/run-all.sh --publier sur chaque base, commit des rapports, puis tools/publier.sh verifier $etiquette"
}

verifier() {
    local etiquette="$1" rapport commit_teste autres tests_complets
    cd "$RACINE"
    [[ -z $(git status --porcelain) ]] || echec "L'arbre de travail a des modifications non commitées."
    [[ $(reference_actuelle) == "$etiquette" ]] || echec "bootstrap.sh ne clone pas $etiquette par défaut : lance d'abord « preparer $etiquette »."
    if grep -ho 'raw\.githubusercontent\.com/[^ ]*' "${FICHIERS[@]}" | grep -qv "/$etiquette/bootstrap\.sh$"; then
        echec "Une commande de la documentation ne pointe pas sur $etiquette."
    fi
    echo "OK  bootstrap.sh et la documentation pointent sur $etiquette."

    # Chaque rapport publié doit décrire cet arbre : cycle complet, sans KO, sur
    # ce commit aux rapports près.
    tests_complets=$(sed -n 's/^TESTS_CONNUS="\(.*\)"$/\1/p' tests/run-all.sh)
    [[ -n $tests_complets ]] || echec "Liste des tests introuvable dans tests/run-all.sh."
    [[ -f docs/rapport-tests.md ]] || echec "docs/rapport-tests.md manque."
    # Un rapport par base de test : tous ceux que le README cite doivent être là.
    while read -r rapport; do
        [[ -f $rapport ]] || echec "$rapport, cité par le README, manque : joue le cycle --publier de cette base."
    done < <(grep -o 'docs/rapport-tests[a-z-]*\.md' README.md | sort -u)
    for rapport in docs/rapport-tests*.md; do
        grep -q '^| Résultat | [0-9]* OK, 0 KO |$' "$rapport" || echec "$rapport n'est pas un rapport sans KO."
        grep -qxF "| Tests demandés | $tests_complets |" "$rapport" || echec "$rapport ne vient pas d'un cycle complet."
        grep -q 'arbre de travail identique au commit : oui' "$rapport" || echec "$rapport vient d'un arbre non commité."
        # shellcheck disable=SC2016
        commit_teste=$(sed -n 's/^| Commit | `\([0-9a-f]*\)`.*/\1/p' "$rapport")
        git cat-file -e "$commit_teste^{commit}" 2>/dev/null || echec "$rapport : commit introuvable ($commit_teste)."
        autres=$(git diff --name-only "$commit_teste" HEAD | grep -v '^docs/rapport-tests' || true)
        [[ -z $autres ]] || echec "$rapport : des fichiers ont changé depuis le commit testé ($commit_teste) : $(echo "$autres" | tr '\n' ' ')"
        echo "OK  $rapport : cycle complet sans KO sur le commit $commit_teste, qui est l'arbre à publier."
    done

    if git rev-parse -q --verify "refs/tags/$etiquette" >/dev/null; then
        [[ $(git rev-parse "$etiquette^{commit}") == "$(git rev-parse HEAD)" ]] \
            || echec "L'étiquette $etiquette existe déjà ici, sur un autre commit. Si elle n'a jamais été publiée : git tag -d $etiquette"
    fi
    exiger_etiquette_non_publiee "$etiquette"
    echo "OK  L'étiquette $etiquette n'est pas encore publiée."
}

pousser() {
    local etiquette="$1" posee_ici=non
    verifier "$etiquette"
    cd "$RACINE"
    if ! git rev-parse -q --verify "refs/tags/$etiquette" >/dev/null; then
        git tag -a "$etiquette" -m "Version $etiquette : testée, voir docs/rapport-tests.md"
        posee_ici=oui
    fi
    # Tout ou rien : la branche et l'étiquette partent ensemble.
    if ! git push --atomic "$DISTANT" HEAD:refs/heads/main "refs/tags/$etiquette"; then
        if [[ $posee_ici == oui ]]; then
            git tag -d "$etiquette" >/dev/null
        fi
        echec "Rien n'a été publié : le dépôt distant a refusé. L'étiquette posée ici a été retirée."
    fi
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
