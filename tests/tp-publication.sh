# TP et TE : le dépôt public. Fichier sourcé par run-all.sh.
# TP fait partie du cycle : le bootstrap de l'arbre de travail contre le dépôt
# public en https (la dernière étiquette publiée), pour éprouver ce que le tunnel
# du banc ne montre pas : la sonde du dépôt et le clone par https.
# TE se lance à part, après une publication (TESTS=TE) : la commande exacte du
# README, depuis l'adresse publique, sur cible propre.
# shellcheck shell=bash

# Adresse https du dépôt public, lue dans bootstrap.sh.
depot_public() {
    # shellcheck disable=SC2016
    sed -n 's|^ *DEPOT_URL="\${DECOUVERTE_REPO_URL:-\(https://.*\)}"$|\1|p' "$RACINE/bootstrap.sh"
}

# commit_publie <adresse> <référence> : commit visé par une étiquette ou une branche.
commit_publie() {
    local adresse="$1" reference="$2" commit
    commit=$(git ls-remote "$adresse" "refs/tags/$reference^{}" | cut -f1)
    if [[ -z $commit ]]; then
        commit=$(git ls-remote "$adresse" "refs/tags/$reference" "refs/heads/$reference" | head -n 1 | cut -f1)
    fi
    printf '%s' "$commit"
}

# commit_installe <fichier de sortie du bootstrap>
commit_installe() {
    sed -n 's/^Commit : \([0-9a-f]*\) .*/\1/p' "$1" | tail -n 1
}

tp_depot_public() {
    local code=0 adresse etiquette attendu installe
    titre "TP : bootstrap de l'arbre de travail contre le dépôt public en https"
    adresse=$(depot_public)
    etiquette=$(git ls-remote --tags --refs --sort=-v:refname "$adresse" 'v*' | head -n 1 | sed 's|.*refs/tags/||')
    if [[ -z $adresse || -z $etiquette ]]; then
        resultat TP KO "dépôt public injoignable ou sans étiquette publiée (adresse « $adresse »)"
        return 0
    fi
    attendu=$(commit_publie "$adresse" "$etiquette")
    lancer_bootstrap TP-depot-public "DECOUVERTE_REPO_URL=$adresse DECOUVERTE_REF=$etiquette" --prenom "$PRENOM_TEST" || code=$?
    installe=$(commit_installe "$SORTIES/TP-depot-public.txt")
    if grep -qF "OK  Dépôt git joignable : $adresse" "$SORTIES/TP-depot-public.txt"; then
        resultat TP OK "la sonde du dépôt public en https réussit (contrôle préalable)"
    else
        resultat TP KO "la sonde du dépôt public en https échoue (voir TP-depot-public.txt)"
    fi
    if ((code == 0)) && grep -q "^BILAN : OK" "$SORTIES/TP-depot-public.txt" && [[ -n $installe && $attendu == "$installe"* ]]; then
        resultat TP OK "clone par https de l'étiquette publiée $etiquette : bilan vert, commit installé $installe (${DUREE} s)"
    else
        resultat TP KO "clone par https de l'étiquette publiée $etiquette : code $code, commit installé « $installe », attendu ${attendu:0:7} (voir TP-depot-public.txt)"
    fi
}

te_version_publiee() {
    local code=0 commande reference adresse attendu installe debut
    titre "TE : la commande exacte du README, depuis l'adresse publique, sur cible propre"
    commande=$(grep -m1 'wget -qO- https://raw.githubusercontent.com/' "$RACINE/README.md" | sed 's/^ *//')
    reference=$(printf '%s' "$commande" | sed -n 's|.*raw\.githubusercontent\.com/[^/]*/[^/]*/\([^/]*\)/bootstrap\.sh.*|\1|p')
    adresse=$(depot_public)
    if [[ -z $commande || -z $reference || -z $adresse ]]; then
        resultat TE KO "commande du jour J introuvable dans README.md"
        return 0
    fi
    attendu=$(commit_publie "$adresse" "$reference")
    echo "Commande : $commande"
    debut=$(date +%s)
    cible "$commande" >"$SORTIES/TE-version-publiee.txt" 2>&1 || code=$?
    installe=$(commit_installe "$SORTIES/TE-version-publiee.txt")
    if ((code == 0)) && grep -q "^BILAN : OK" "$SORTIES/TE-version-publiee.txt" && [[ -n $installe && -n $attendu && $attendu == "$installe"* ]]; then
        resultat TE OK "commande du README (référence $reference) sur cible propre : bilan vert en $(($(date +%s) - debut)) s, commit installé $installe, celui de la référence publiée"
    else
        resultat TE KO "commande du README (référence $reference) : code $code, commit installé « $installe », attendu ${attendu:0:7} (voir TE-version-publiee.txt)"
    fi
}
