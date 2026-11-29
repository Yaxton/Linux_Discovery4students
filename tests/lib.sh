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
# Tunnels qu'un test ajoute à ceux du dépôt local (T11 : les proxys de lab),
# sous la forme d'options de ssh : -R port:127.0.0.1:port.
TUNNELS_EN_PLUS=()

SORTIES="${SORTIES:-$RACINE/dist/rapports/$(date +%Y%m%d-%H%M%S)}"
RESULTATS="$SORTIES/resultats.tsv"
SERVEUR_DIR=""
COMMIT_FIGE=""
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
    cible_tunnel_entree "$@" </dev/null
}

# La même, qui lit la suite de ses commandes sur l'entrée standard.
cible_tunnel_entree() {
    ssh -o BatchMode=yes -o ExitOnForwardFailure=yes \
        -R "$PORT_HTTP:127.0.0.1:$PORT_HTTP" -R "$PORT_GIT:127.0.0.1:$PORT_GIT" \
        "${TUNNELS_EN_PLUS[@]}" "$CIBLE" "$@"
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
        git -C "$RACINE" read-tree HEAD && git -C "$RACINE" add -A && git -C "$RACINE" write-tree
    ) || arbre=""
    rm -f "$index"
    if [[ ! $arbre =~ ^[0-9a-f]{40}$ ]]; then
        echo "KO  Impossible de figer l'arbre de travail : rien ne peut être servi à la cible." >&2
        return 1
    fi
    # Le commit auquel l'arbre figé est comparé : c'est lui que le rapport citera,
    # même si un autre commit est fait pendant le cycle.
    COMMIT_FIGE=$(git -C "$RACINE" rev-parse HEAD)
    COMMIT_TEST=$(git -C "$RACINE" commit-tree "$arbre" -p "$COMMIT_FIGE" -m "Instantané de test")
    git -C "$RACINE" update-ref "$REF_TEST" "$COMMIT_TEST"
    # Les rapports publiés ne comptent pas : ce sont les cycles qui les écrivent.
    if git -C "$RACINE" diff --quiet "$COMMIT_FIGE" "$arbre" -- . ':(exclude)docs/rapport-tests*.md'; then
        ARBRE_PROPRE=oui
    else
        ARBRE_PROPRE=non
    fi
}

servir_demarrer() {
    figer_arbre
    SERVEUR_DIR=$(mktemp -d)
    git -C "$RACINE" show "$REF_TEST:bootstrap.sh" >"$SERVEUR_DIR/bootstrap.sh"
    # Les serveurs ne doivent pas hériter du verrou du cycle (descripteur 9).
    python3 -m http.server "$PORT_HTTP" --bind 127.0.0.1 --directory "$SERVEUR_DIR" \
        >"$SORTIES/serveur-http.log" 2>&1 9>&- &
    PID_HTTP=$!
    git daemon --reuseaddr --listen=127.0.0.1 --port="$PORT_GIT" \
        --base-path="$(dirname "$RACINE")" --export-all "$RACINE" \
        >"$SORTIES/serveur-git.log" 2>&1 9>&- &
    PID_GIT=$!
    sleep 1
    # Preuve de service : c'est bien l'arbre figé qui est servi, par nos deux serveurs.
    if ! kill -0 "$PID_HTTP" || ! kill -0 "$PID_GIT"; then
        echo "KO  Un serveur local n'a pas démarré (port $PORT_HTTP ou $PORT_GIT déjà pris ?)." >&2
        return 1
    fi
    if [[ $(wget -qO- "http://127.0.0.1:$PORT_HTTP/bootstrap.sh" | sha256sum) != "$(sha256sum <"$SERVEUR_DIR/bootstrap.sh")" ]]; then
        echo "KO  Le serveur HTTP local ne sert pas le bootstrap.sh figé." >&2
        return 1
    fi
    if [[ $(git ls-remote "git://127.0.0.1:$PORT_GIT/$(basename "$RACINE")" "$REF_TEST" | cut -f1) != "$COMMIT_TEST" ]]; then
        echo "KO  Le serveur git local ne sert pas le commit de test." >&2
        return 1
    fi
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
    local nom="$1" variables="$2" debut code=0 options=""
    shift 2
    # Chaque option est protégée : un prénom peut contenir une espace ou une apostrophe.
    if (($# > 0)); then
        options=$(printf '%q ' "$@")
    fi
    debut=$(date +%s)
    cible_tunnel "set -o pipefail; wget -qO- $URL_BOOTSTRAP | sudo env DECOUVERTE_REPO_URL=$URL_DEPOT DECOUVERTE_REF=$REF_TEST $variables bash -s -- $options" \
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

# Caractères que la règle de typographie du projet interdit, chacun suivi de
# ce qui le remplace dans une sortie réelle recopiée dans le rapport : tiret
# cadratin, puis flèches simples et doubles. Ils sont écrits en octets, pour
# que ce fichier ne les contienne pas lui-même.
TYPO_INTERDITE=(
    "$(printf '\342\200\224')" "-"
    "$(printf '\342\206\220')" "<-"
    "$(printf '\342\206\221')" "^"
    "$(printf '\342\206\222')" "->"
    "$(printf '\342\206\223')" "v"
    "$(printf '\342\206\224')" "<->"
    "$(printf '\342\207\220')" "<="
    "$(printf '\342\207\222')" "=>"
    "$(printf '\342\207\224')" "<=>"
)
# Les mêmes, en options de « grep -F » (recherche) et de « sed » (remplacement).
TYPO_GREP=()
TYPO_SED=()
for ((rang_typo = 0; rang_typo < ${#TYPO_INTERDITE[@]}; rang_typo += 2)); do
    TYPO_GREP+=(-e "${TYPO_INTERDITE[rang_typo]}")
    TYPO_SED+=(-e "s/${TYPO_INTERDITE[rang_typo]}/${TYPO_INTERDITE[rang_typo + 1]}/g")
done
unset rang_typo

# typographie_interdite FICHIER... : affiche, avec leur numéro, les lignes qui
# portent un caractère interdit. Vrai s'il y en a au moins une.
typographie_interdite() {
    LC_ALL=C grep -n -I -F "${TYPO_GREP[@]}" -- "$@"
}

# Retire des sorties ce qui décrit le lab (adresses privées, nom de la cible)
# et ce que la règle de typographie interdit dans un fichier du dépôt : une
# commande du système peut afficher une flèche (« Created symlink ... »).
NOM_CIBLE=""
assainir() {
    if [[ -z $NOM_CIBLE ]]; then
        NOM_CIBLE=$(cible hostname 2>/dev/null || echo cible-inconnue)
    fi
    # Lignes du journal système (« date heure MACHINE programme[numéro]: ... »,
    # affichées par systemctl status) : le nom de la machine devient « cible ».
    sed -E \
        "${TYPO_SED[@]}" \
        -e 's/^([[:alpha:]éû]+\.? +[0-9]{1,2} [0-9]{2}:[0-9]{2}:[0-9]{2}) [^ ]+ ([^ ]+(\[[0-9]+\])?:)/\1 cible \2/' \
        -e "s/@$NOM_CIBLE\b/@cible/g" \
        -e "s/\b$CIBLE\b/<cible>/g" \
        -e 's/\b192\.168\.[0-9]{1,3}\.[0-9]{1,3}\b/<adresse du lab>/g' \
        -e 's/\b10\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\b/<adresse du lab>/g' \
        -e 's/\b172\.(1[6-9]|2[0-9]|3[01])\.[0-9]{1,3}\.[0-9]{1,3}\b/<adresse du lab>/g' \
        -e 's/\bfe80:[0-9a-fA-F:]+/<adresse du lab>/g' \
        -e 's/\bf[cd][0-9a-fA-F]{2}:[0-9a-fA-F:]+/<adresse du lab>/g' \
        -e 's/\b100\.(6[4-9]|[7-9][0-9]|1[01][0-9]|12[0-7])\.[0-9]{1,3}\.[0-9]{1,3}\b/<adresse du lab>/g'
}
