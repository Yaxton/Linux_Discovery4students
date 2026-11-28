# Fonctions communes des tests. Fichier sourcé par tests/run-all.sh.
# Les variables définies ici sont lues par les fichiers qui sourcent celui-ci.
# shellcheck shell=bash disable=SC2034

RACINE=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
CIBLE=$("$RACINE/tools/lab-reset.sh" cible)
PRENOM_TEST="${PRENOM_TEST:-Alex}"

# La cible ne joint pas la machine de dev : le dépôt local lui est servi par
# un tunnel SSH inverse, elle le voit sur sa propre boucle locale.
PORT_HTTP=18099
PORT_GIT=19418
REF_TEST=refs/tests/courant
URL_BOOTSTRAP="http://127.0.0.1:$PORT_HTTP/bootstrap.sh"
URL_DEPOT="git://127.0.0.1:$PORT_GIT/$(basename "$RACINE")"

SORTIES="${SORTIES:-$RACINE/dist/rapports/$(date +%Y%m%d-%H%M%S)}"
RESULTATS="$SORTIES/resultats.tsv"
SERVEUR_DIR=""
PID_HTTP=""
PID_GIT=""
DUREE=0

titre() { printf '\n=== %s ===\n' "$*"; }

# resultat <test> <OK|KO> <texte>
resultat() {
    printf '%s  %s : %s\n' "$2" "$1" "$3"
    printf '%s\t%s\t%s\n' "$1" "$2" "$3" >>"$RESULTATS"
}

# Commande sur la cible, sans entrée standard.
cible() {
    ssh -o BatchMode=yes "$CIBLE" "$@" </dev/null
}

# Script bash lu sur l'entrée standard et exécuté sur la cible.
cible_script() {
    ssh -o BatchMode=yes "$CIBLE" 'bash -s'
}

# Commande lancée sur la cible dans une session du stagiaire. « su - » donne
# le même environnement qu'une vraie ouverture de session (PATH et langue de
# /etc/environment), ce que « sudo -i » ne fait pas.
# Usage : en_stagiaire 'commande'   (sans apostrophe dans la commande)
en_stagiaire() {
    cible "sudo su - stagiaire -c '$1'"
}

# Commande sur la cible avec le tunnel vers le dépôt local.
cible_tunnel() {
    ssh -o BatchMode=yes -o ExitOnForwardFailure=yes \
        -R "$PORT_HTTP:127.0.0.1:$PORT_HTTP" -R "$PORT_GIT:127.0.0.1:$PORT_GIT" \
        "$CIBLE" "$@" </dev/null
}

# --- Dépôt local servi à la cible --------------------------------------------

# Fige l'arbre de travail (fichiers non suivis compris, fichiers ignorés exclus)
# dans un commit hors branche, pour tester sans rien pousser ni commiter.
figer_arbre() {
    local index arbre
    index=$(mktemp)
    rm -f "$index"
    arbre=$(
        export GIT_INDEX_FILE="$index"
        git -C "$RACINE" read-tree HEAD
        git -C "$RACINE" add -A
        git -C "$RACINE" write-tree
    )
    rm -f "$index"
    COMMIT_TEST=$(git -C "$RACINE" commit-tree "$arbre" -p HEAD -m "Instantané de test")
    git -C "$RACINE" update-ref "$REF_TEST" "$COMMIT_TEST"
    if [[ $arbre == "$(git -C "$RACINE" rev-parse 'HEAD^{tree}')" ]]; then
        ARBRE_PROPRE=oui
    else
        ARBRE_PROPRE=non
    fi
}

servir_demarrer() {
    figer_arbre
    SERVEUR_DIR=$(mktemp -d)
    git -C "$RACINE" show "$REF_TEST:bootstrap.sh" >"$SERVEUR_DIR/bootstrap.sh"
    python3 -m http.server "$PORT_HTTP" --bind 127.0.0.1 --directory "$SERVEUR_DIR" \
        >"$SORTIES/serveur-http.log" 2>&1 &
    PID_HTTP=$!
    git daemon --reuseaddr --listen=127.0.0.1 --port="$PORT_GIT" \
        --base-path="$(dirname "$RACINE")" --export-all "$RACINE" \
        >"$SORTIES/serveur-git.log" 2>&1 &
    PID_GIT=$!
    sleep 1
    kill -0 "$PID_HTTP" "$PID_GIT"
}

servir_arreter() {
    if [[ -n $PID_HTTP ]]; then kill "$PID_HTTP" 2>/dev/null || true; fi
    if [[ -n $PID_GIT ]]; then kill "$PID_GIT" 2>/dev/null || true; fi
    if [[ -n $SERVEUR_DIR ]]; then rm -rf "$SERVEUR_DIR"; fi
    PID_HTTP=""
    PID_GIT=""
    SERVEUR_DIR=""
}

# --- Bootstrap lancé comme le jour J --------------------------------------------

# lancer_bootstrap <nom de sortie> <variables en plus> [options de bootstrap.sh]
# Écrit la sortie dans $SORTIES/<nom>.txt, renseigne DUREE, rend le code de retour.
lancer_bootstrap() {
    local nom="$1" variables="$2" debut code=0
    shift 2
    debut=$(date +%s)
    cible_tunnel "set -o pipefail; wget -qO- $URL_BOOTSTRAP | sudo env DECOUVERTE_REPO_URL=$URL_DEPOT DECOUVERTE_REF=$REF_TEST $variables bash -s -- $*" \
        >"$SORTIES/$nom.txt" 2>&1 || code=$?
    DUREE=$(($(date +%s) - debut))
    return "$code"
}

# --- Internet coupé sur la cible, SSH du lab conservé -----------------------

couper_internet() {
    cible_script <<'EOF'
sudo nft -f - <<'NFT'
table inet lab_coupure {
    chain sortie {
        type filter hook output priority 0; policy drop;
        oifname "lo" accept
        ct state established,related accept
    }
}
NFT
EOF
}

retablir_internet() {
    cible 'sudo nft delete table inet lab_coupure'
}

# --- Rapport ------------------------------------------------------------------

# Retire des sorties ce qui décrit le lab : adresses privées, nom de la cible.
NOM_CIBLE=""
assainir() {
    if [[ -z $NOM_CIBLE ]]; then
        NOM_CIBLE=$(cible hostname 2>/dev/null || echo cible-inconnue)
    fi
    sed -E \
        -e "s/@$NOM_CIBLE\b/@cible/g" \
        -e 's/\b192\.168\.[0-9]{1,3}\.[0-9]{1,3}\b/<adresse du lab>/g' \
        -e 's/\b100\.(6[4-9]|[7-9][0-9]|1[01][0-9]|12[0-7])\.[0-9]{1,3}\.[0-9]{1,3}\b/<adresse du lab>/g'
}
