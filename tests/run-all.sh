#!/usr/bin/env bash
# run-all.sh : cycle de test complet, depuis la machine de dev, sans intervention.
#
#   tests/run-all.sh              cycle complet depuis le snapshot propre
#   tests/run-all.sh --publier    idem, puis copie le rapport dans docs/ (un fichier par base de test)
#
# La variable TESTS limite le cycle (exemple : TESTS="T10" tests/run-all.sh).
# Après une publication : TESTS=TE tests/run-all.sh joue la commande du README,
# et TESTS=T11P tests/run-all.sh celle du dépannage (section 3), derrière un proxy.
# Les sorties brutes vont dans dist/rapports/<date>/ (non versionné).
set -Eeuo pipefail

PUBLIER=non
if (($# > 1)) || [[ -n ${1:-} && ${1:-} != --publier ]]; then
    echo "Usage : $0 [--publier]" >&2
    exit 2
fi
if [[ ${1:-} == --publier ]]; then
    PUBLIER=oui
fi

# Garde-fou : un cycle ne doit jamais en lancer un autre, même indirectement.
if [[ -n ${DECOUVERTE_CYCLE_EN_COURS:-} ]]; then
    echo "KO  Un cycle de test est déjà en cours et tente de se relancer : refusé." >&2
    exit 3
fi
export DECOUVERTE_CYCLE_EN_COURS=1

# shellcheck source=tests/lib.sh
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

# Garde-fou : un seul cycle à la fois sur la cible.
mkdir -p "$RACINE/dist"
exec 9>"$RACINE/dist/cycle.verrou"
if ! flock -n 9; then
    echo "KO  Un autre cycle de test tourne déjà sur cette machine." >&2
    exit 3
fi
# shellcheck source=tests/t10-qualite.sh
. "$RACINE/tests/t10-qualite.sh"
# shellcheck source=tests/t09-prealables.sh
. "$RACINE/tests/t09-prealables.sh"
# shellcheck source=tests/t01-bootstrap.sh
. "$RACINE/tests/t01-bootstrap.sh"
# shellcheck source=tests/t06-gameshell.sh
. "$RACINE/tests/t06-gameshell.sh"
# shellcheck source=tests/t03-ctf.sh
. "$RACINE/tests/t03-ctf.sh"
# shellcheck source=tests/ta-accueil.sh
. "$RACINE/tests/ta-accueil.sh"
# shellcheck source=tests/tp-publication.sh
. "$RACINE/tests/tp-publication.sh"
# shellcheck source=tests/t11-proxy.sh
. "$RACINE/tests/t11-proxy.sh"
# shellcheck source=tests/tl-reseau-lent.sh
. "$RACINE/tests/tl-reseau-lent.sh"

TESTS="${TESTS:-T10 T9 T1 T2 T3 T5 T6 TA TP T11}"
DEBUT_CYCLE=$(date +%s)
MEDIA_INFO="non relevé"

TESTS_CONNUS="T10 T9 T1 T2 T3 T5 T6 TA TP T11"
# Hors du cycle, à lancer seuls après une publication : TESTS=TE tests/run-all.sh,
# puis TESTS=T11P tests/run-all.sh
TESTS_HORS_CYCLE="TE T11P TL"

demande() { [[ " $TESTS " == *" $1 "* ]]; }

# Un nom de test inconnu ne doit pas donner un cycle vert qui n'a rien exécuté.
for test_demande in $TESTS; do
    if [[ " $TESTS_CONNUS $TESTS_HORS_CYCLE " != *" $test_demande "* ]]; then
        echo "Test inconnu : $test_demande (connus : $TESTS_CONNUS $TESTS_HORS_CYCLE ; T4 fait partie de T3)." >&2
        exit 2
    fi
done

if [[ $PUBLIER == oui ]]; then
    # Un rapport publié vient d'un cycle complet, et son nom est contrôlé avant
    # de commencer, pas au bout de dix minutes.
    if [[ $TESTS != "$TESTS_CONNUS" ]]; then
        echo "--publier demande un cycle complet : ne pas limiter TESTS." >&2
        exit 2
    fi
    "$RACINE/tools/lab-reset.sh" rapport >/dev/null
fi

remise_a_zero() {
    titre "Remise à zéro de la cible"
    "$RACINE/tools/lab-reset.sh" reset
}

ecrire_rapport() {
    local rapport="$SORTIES/rapport.md" nb_ok nb_ko fichier
    # shellcheck source=/dev/null
    . "$RACINE/iso-reference.env"
    nb_ok=$(grep -c $'\tOK\t' "$RESULTATS" || true)
    nb_ko=$(grep -c $'\tKO\t' "$RESULTATS" || true)
    {
        echo "# Rapport de tests"
        echo
        echo "Rapport écrit par \`tests/run-all.sh\`. Toutes les sorties ci-dessous sont réelles."
        echo
        echo "| | |"
        echo "|---|---|"
        echo "| Date | $(date '+%F %T %Z') |"
        echo "| ISO de référence | \`${ISO_NOM:-inconnue}\` |"
        echo "| SHA256 de l'ISO | \`${ISO_SHA256:-inconnue}\` |"
        echo "| \`media-info\` de la cible | $MEDIA_INFO |"
        echo "| Base de test | $("$RACINE/tools/lab-reset.sh" base) |"
        echo "| Commit | \`$(git -C "$RACINE" rev-parse --short "${COMMIT_FIGE:-HEAD}")\` (arbre de travail identique au commit : $ARBRE_PROPRE) |"
        echo "| Tests demandés | $TESTS |"
        echo "| Durée du bootstrap (T1) | ${DUREE_T1} s |"
        echo "| Durée du second passage (T2) | ${DUREE_T2} s |"
        echo "| Durée du cycle | $(($(date +%s) - DEBUT_CYCLE)) s |"
        echo "| Résultat | $nb_ok OK, $nb_ko KO |"
        echo
        echo "## Résultats"
        echo
        echo "| Test | Résultat | Détail |"
        echo "|---|---|---|"
        while IFS=$'\t' read -r test verdict detail; do
            echo "| $test | $verdict | $detail |"
        done <"$RESULTATS"
        echo
        echo "## Reste à valider à la main"
        echo
        cat "$RACINE/tests/reste-a-valider.md"
        echo
        echo "## Sorties réelles"
        for fichier in "$SORTIES"/T*.txt; do
            [[ -f $fichier ]] || continue
            echo
            echo "### $(basename "$fichier" .txt)"
            echo
            echo '```text'
            assainir <"$fichier"
            echo '```'
        done
    } >"$rapport"
    echo
    echo "Rapport : $rapport"
    if [[ $PUBLIER == oui ]]; then
        local destination
        destination="docs/$("$RACINE/tools/lab-reset.sh" rapport)"
        cp "$rapport" "$RACINE/$destination"
        echo "Copié dans $destination"
    fi
}

# Appelée par le piège EXIT posé dans derouler.
# shellcheck disable=SC2329
terminer() {
    local code=$?
    trap - EXIT
    # Un cycle interrompu ne laisse derrière lui ni proxy de lab ni serveur.
    proxy_arreter
    servir_arreter
    exit "$code"
}

# Tout le déroulé est dans une fonction : bash a ainsi lu ce fichier en entier
# avant de commencer, et le modifier pendant un cycle ne le fait pas dérailler.
derouler() {
    mkdir -p "$SORTIES"
    : >"$RESULTATS"
    trap terminer EXIT
    ARBRE_PROPRE=inconnu

    if demande T10; then
        t10_qualite
    fi

    if demande T9 || demande T1 || demande T2 || demande T3 || demande T5 || demande T6 || demande TA || demande TP || demande T11 || demande TL; then
        servir_demarrer
        echo "Arbre servi à la cible : commit de test $COMMIT_TEST (identique à HEAD : $ARBRE_PROPRE)"
    fi

    if demande T9; then
        remise_a_zero
        MEDIA_INFO=$(cible 'cat /var/log/installer/media-info 2>/dev/null' || echo "absent")
        t9_prealables
    fi

    if demande T1; then
        if ! demande T9; then
            remise_a_zero
            MEDIA_INFO=$(cible 'cat /var/log/installer/media-info 2>/dev/null' || echo "absent")
        fi
        t1_bootstrap || true
    fi

    if demande T2; then
        t2_second_passage
    fi

    # Les tests suivants supposent une cible déjà préparée par T1.
    # T3 enchaîne lui-même T4 (étanchéité), avant puis après la résolution.
    if demande T3; then
        t3_ctf
    fi

    if demande T5; then
        t5_reboot_reset
    fi

    if demande TA; then
        ta_accueil
        ta_optionnel_absent
        ta_prenom_compose
        ta_clavier
    fi

    if demande T6; then
        t6_gameshell
        t6_gameshell_etendu
    fi

    if demande T9; then
        remise_a_zero
        t9_verrou
        t9_verrou_sans_installation
        remise_a_zero
        t9_horloge
    fi

    if demande TP; then
        remise_a_zero
        tp_depot_public
    fi

    if demande T11; then
        remise_a_zero
        MEDIA_INFO=$(cible 'cat /var/log/installer/media-info 2>/dev/null' || echo "absent")
        t11_proxy
    fi

    if demande TE; then
        remise_a_zero
        te_version_publiee
    fi

    if demande TL; then
        remise_a_zero
        tl_reseau_lent
    fi

    # T11P remet lui-même la cible à zéro, une fois sa commande trouvée.
    if demande T11P; then
        t11_proxy_publie
    fi

    # Chaque test demandé doit avoir rendu au moins un résultat.
    local test_demande
    for test_demande in $TESTS; do
        if ! grep -q "^$test_demande"$'\t' "$RESULTATS"; then
            resultat "$test_demande" KO "test demandé mais aucun résultat produit"
        fi
    done

    ecrire_rapport
    titre "Bilan du cycle"
    column -t -s $'\t' "$RESULTATS" || cat "$RESULTATS"
    if grep -q $'\tKO\t' "$RESULTATS"; then
        echo "CYCLE : KO"
        exit 1
    fi
    echo "CYCLE : OK"
}

derouler
exit $?
