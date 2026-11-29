#!/usr/bin/env bash
# bootstrap.sh : prépare en une commande une VM pour la journée découverte Linux.
#
# En ligne, dans un terminal de la session admin :
#   wget -qO- https://raw.githubusercontent.com/Yaxton/Linux_Discovery4students/v4/bootstrap.sh | sudo bash -s -- --prenom Alex
#
# Options : --prenom PRENOM, --mot-de-passe MOT, --proxy URL, --aide.
# Variables : DECOUVERTE_REPO_URL et DECOUVERTE_REF (dépôt et référence git à utiliser).
# Sans --proxy, un proxy déjà dans l'environnement (https_proxy, http_proxy) est repris.
#
# Tout le corps est dans des fonctions, appelées à la dernière ligne : un
# téléchargement tronqué n'exécute rien.
set -Eeuo pipefail

principal() {
    DEPOT_URL="${DECOUVERTE_REPO_URL:-https://github.com/Yaxton/Linux_Discovery4students.git}"
    DEPOT_REF="${DECOUVERTE_REF:-v4}"
    OS_ID_ATTENDU=ubuntu
    OS_VERSION_ATTENDUE=26.04
    ARCH_ATTENDUE=amd64
    DESTINATION=/opt/decouverte
    JOURNAL=/var/log/decouverte-bootstrap.log
    TRAVAIL=/run/decouverte-bootstrap
    ESPACE_MIN_MO=5120
    RAM_MIN_MO=1800
    # 27 novembre 2026, 00:00 UTC : une horloge antérieure est forcément fausse.
    HORLOGE_PLANCHER=1795737600
    VERROU_ATTENTE_MAX=600
    # Durée maximale d'une sonde du réseau, en secondes. Sans elle, wget essaie
    # tour à tour chaque adresse d'un miroir qui en a dix-huit : plus de six
    # minutes d'écran muet sur un réseau où seul un proxy sort.
    SONDE_MAX=30

    PRENOM=""
    MOT_DE_PASSE="linux"
    PROXY=""
    # Le proxy retenu sans son identifiant, d'où il vient, et l'identifiant
    # lui-même (« nom:motdepasse@ »), qui n'est jamais affiché ni journalisé.
    PROXY_AFFICHABLE=""
    PROXY_ORIGINE=""
    PROXY_IDENTIFIANT=""
    ETAPE=0
    NB_ETAPES=8
    TITRE_ETAPE="démarrage"
    REMEDE=""
    JOURNAL_OUVERT=0
    COMMIT="inconnu"
    RECAP_ANSIBLE=""
    SORTIE_VERIFICATION=""
    COMMANDE_EN_COURS=""
    DEBUT=$(date +%s)

    export LC_ALL=C.UTF-8
    export DEBIAN_FRONTEND=noninteractive
    export NEEDRESTART_SUSPEND=1
    # Aucune question interactive : rien ne lit le clavier, et git ne demande
    # jamais un identifiant sur le terminal.
    export GIT_TERMINAL_PROMPT=0
    exec </dev/null

    lire_options "$@"
    exiger_root
    ouvrir_journal
    trap 'sur_erreur "$?" "$LINENO" "$BASH_COMMAND"' ERR

    etape "Contrôles préalables"
    controles_prealables
    etape "Mises à jour automatiques en pause"
    liberer_verrou_dpkg
    etape "Index des paquets"
    mettre_a_jour_index
    etape "Outils de base (git, ansible-core)"
    installer_outils
    etape "Récupération du dépôt"
    recuperer_depot
    etape "Configuration de la machine (quelques minutes)"
    lancer_playbook
    etape "Nettoyage"
    nettoyer
    etape "Vérification"
    verifier_machine
    bilan
}

aide() {
    cat <<'EOF'
Usage : sudo bash bootstrap.sh [--prenom PRENOM] [--mot-de-passe MOT] [--proxy URL]

  --prenom PRENOM       prénom du stagiaire, affiché dans les messages d'accueil
  --mot-de-passe MOT    mot de passe du compte stagiaire (par défaut : linux)
  --proxy URL           proxy HTTP à utiliser pendant l'installation
                        (exemple : http://proxy.exemple.fr:3128 ; toujours
                        http://, même pour du HTTPS ; jamais de mot de passe
                        ici, voir docs/depannage.md, section 3)
  --aide                affiche cette aide

Variables d'environnement : DECOUVERTE_REPO_URL et DECOUVERTE_REF choisissent
le dépôt et la référence git (par défaut : le dépôt public, à la version de ce
script). Sans --proxy, la première variable non vide parmi https_proxy,
http_proxy, HTTPS_PROXY et HTTP_PROXY donne le proxy.
EOF
}

lire_options() {
    while (($# > 0)); do
        case "$1" in
            --prenom)
                (($# >= 2)) || abandonner "L'option --prenom attend une valeur."
                PRENOM="$2"
                shift 2
                ;;
            --prenom=*)
                PRENOM="${1#*=}"
                shift
                ;;
            --mot-de-passe)
                (($# >= 2)) || abandonner "L'option --mot-de-passe attend une valeur."
                MOT_DE_PASSE="$2"
                shift 2
                ;;
            --mot-de-passe=*)
                MOT_DE_PASSE="${1#*=}"
                shift
                ;;
            --proxy)
                (($# >= 2)) || abandonner "L'option --proxy attend une URL."
                PROXY="$2"
                shift 2
                ;;
            --proxy=*)
                PROXY="${1#*=}"
                shift
                ;;
            -h | --aide | --help)
                aide
                exit 0
                ;;
            *)
                abandonner "Option inconnue : $1 (voir --aide)."
                ;;
        esac
    done

    local motif_prenom="^[[:alpha:]][[:alpha:] '-]{0,29}\$"
    if [[ -n $PRENOM && ! $PRENOM =~ $motif_prenom ]]; then
        abandonner "Prénom refusé : des lettres, espaces, tirets ou apostrophes, 30 caractères au plus."
    fi
    if [[ -z $MOT_DE_PASSE || $MOT_DE_PASSE == *$'\n'* ]]; then
        abandonner "Mot de passe refusé : il ne peut pas être vide."
    fi
    # Ansible lirait ces suites de caractères comme des instructions de gabarit.
    if [[ $MOT_DE_PASSE == *'{{'* || $MOT_DE_PASSE == *'{%'* || $MOT_DE_PASSE == *'{#'* ]]; then
        abandonner "Mot de passe refusé : il ne doit contenir ni {{ ni {% ni {#."
    fi
    lire_proxy
}

# Retient le proxy de l'option --proxy ou, à défaut, celui de l'environnement,
# et le donne à wget, apt et git pour la durée du bootstrap.
lire_proxy() {
    local variable autorite origine="option --proxy" refus="Proxy refusé"
    if [[ -z $PROXY ]]; then
        # wget et apt ne lisent que les minuscules, et chacun sa variable : la
        # première qui est renseignée sert pour les quatre.
        for variable in https_proxy http_proxy HTTPS_PROXY HTTP_PROXY; do
            if [[ -n ${!variable:-} ]]; then
                PROXY="${!variable}"
                origine="variable $variable"
                refus="Proxy refusé (variable $variable)"
                break
            fi
        done
    fi
    [[ -n $PROXY ]] || return 0
    # wget n'accepte que cette forme, y compris pour joindre un site en https.
    [[ $PROXY =~ ^http://[^[:space:]]+$ ]] || abandonner "$refus : attendu http://hote:port (http://, même pour du HTTPS)."
    # Un seul « @ » au plus avant l'hôte. Un second vient d'un mot de passe non
    # encodé : wget couperait l'adresse au mauvais endroit et recopierait la fin
    # du mot de passe dans ses messages. La valeur n'est pas affichée ici.
    autorite="${PROXY#http://}"
    autorite="${autorite%%/*}"
    if [[ $autorite == *@*@* ]]; then
        abandonner "$refus : un @ dans le mot de passe s'écrit %40 (docs/depannage.md, section 3)."
    fi
    export http_proxy="$PROXY" https_proxy="$PROXY" HTTP_PROXY="$PROXY" HTTPS_PROXY="$PROXY"
    # Les adresses de cette machine (mission 8) ne passent pas par le proxy.
    no_proxy="${no_proxy:-${NO_PROXY:-}}"
    export no_proxy="${no_proxy:+$no_proxy,}localhost,127.0.0.1,::1"
    export NO_PROXY="$no_proxy"
    # Un proxy d'entreprise annonce souvent plusieurs méthodes d'identification :
    # git choisirait Negotiate, sans ticket, là où wget et apt passent en Basic.
    export GIT_HTTP_PROXY_AUTHMETHOD="${GIT_HTTP_PROXY_AUTHMETHOD:-basic}"
    PROXY_AFFICHABLE="$PROXY"
    PROXY_ORIGINE="$origine"
    if [[ $PROXY == *@* ]]; then
        PROXY_IDENTIFIANT="${PROXY#http://}"
        PROXY_IDENTIFIANT="${PROXY_IDENTIFIANT%@*}@"
        PROXY_AFFICHABLE="http://${PROXY##*@}"
        PROXY_ORIGINE+=", identifiant non affiché"
    fi
}

# --- Affichage et journal ---------------------------------------------------

journaliser() {
    local texte="$*"
    if ((JOURNAL_OUVERT == 1)); then
        if [[ -n $PROXY_IDENTIFIANT ]]; then
            texte="${texte//"$PROXY_IDENTIFIANT"/}"
        fi
        printf '%s %s\n' "$(date '+%F %T')" "$texte" >>"$JOURNAL"
    fi
}

# Filtre : recopie son entrée sans l'identifiant du proxy. Un outil peut
# recopier l'adresse du proxy, mot de passe compris, dans un message d'erreur.
sans_identifiant() {
    local ligne
    while IFS= read -r ligne || [[ -n $ligne ]]; do
        printf '%s\n' "${ligne//"$PROXY_IDENTIFIANT"/}"
    done
}

dire() {
    printf '%s\n' "$*"
    journaliser "$*"
}

abandonner() {
    printf 'KO  %s\n' "$*" >&2
    journaliser "ABANDON : $*"
    exit 2
}

etape() {
    ETAPE=$((ETAPE + 1))
    TITRE_ETAPE="$1"
    REMEDE=""
    dire ""
    dire "[$ETAPE/$NB_ETAPES] $TITRE_ETAPE"
}

# Exécute une commande, sortie dans le journal uniquement.
executer() {
    journaliser "+ $*"
    COMMANDE_EN_COURS="$*"
    if [[ -n $PROXY_IDENTIFIANT ]]; then
        "$@" 2>&1 | sans_identifiant >>"$JOURNAL"
    else
        "$@" >>"$JOURNAL" 2>&1
    fi
    COMMANDE_EN_COURS=""
}

# Appelée par le piège ERR posé dans principal.
# shellcheck disable=SC2329
sur_erreur() {
    local code="$1" ligne="$2" commande="$3"
    trap - ERR
    if [[ -n $COMMANDE_EN_COURS ]]; then
        commande="$COMMANDE_EN_COURS"
    fi
    printf '\nKO  Étape %s/%s (%s) : échec.\n' "$ETAPE" "$NB_ETAPES" "$TITRE_ETAPE"
    printf '    Commande : %s (code %s, ligne %s)\n' "$commande" "$code" "$ligne"
    if [[ -n $REMEDE ]]; then
        printf '    -> %s\n' "$REMEDE"
    fi
    if ((JOURNAL_OUVERT == 1)); then
        journaliser "ÉCHEC étape $ETAPE ($TITRE_ETAPE) : $commande (code $code, ligne $ligne)"
        printf '    Dernières lignes du journal :\n'
        tail -n 15 "$JOURNAL" | sed 's/^/      | /'
        printf '    Journal complet : sudo less %s\n' "$JOURNAL"
    fi
    printf "\nBILAN : KO. La machine n'est pas prête. Corrige puis relance la même commande.\n"
    exit 1
}

exiger_root() {
    if ((EUID != 0)); then
        abandonner "Ce script doit être lancé en root. Relance la même commande avec sudo devant bash."
    fi
}

ouvrir_journal() {
    if [[ ! -e $JOURNAL ]]; then
        (umask 077 && : >"$JOURNAL")
    fi
    chown root:root "$JOURNAL"
    chmod 0600 "$JOURNAL"
    JOURNAL_OUVERT=1
    {
        printf '\n==============================================================\n'
        printf '%s bootstrap découverte : dépôt %s, référence %s\n' "$(date '+%F %T')" "$DEPOT_URL" "$DEPOT_REF"
    } >>"$JOURNAL"
    dire "Journée découverte Linux : préparation de la machine"
    dire "Journal complet : $JOURNAL"
    if [[ -n $PROXY_AFFICHABLE ]]; then
        dire "Proxy : $PROXY_AFFICHABLE ($PROXY_ORIGINE)"
    fi
}

# --- Étape 1 : contrôles préalables (aucune modification du système) --------

NB_KO_PREALABLES=0
# Avertissements et leurs corrections, deux par deux, rappelés dans le bilan.
AVERTISSEMENTS=()

prealable_ok() { dire "  OK  $1"; }

prealable_avertissement() {
    AVERTISSEMENTS+=("$1" "$2")
    dire "  !!  $1"
    dire "      -> $2"
}

prealable_ko() {
    NB_KO_PREALABLES=$((NB_KO_PREALABLES + 1))
    dire "  KO  $1"
    dire "      -> $2"
}

controles_prealables() {
    NB_KO_PREALABLES=0
    AVERTISSEMENTS=()
    prealable_systeme
    prealable_espace
    prealable_memoire
    prealable_horloge
    prealable_clavier
    prealable_reseau
    if ((NB_KO_PREALABLES > 0)); then
        dire ""
        dire "BILAN : KO. $NB_KO_PREALABLES contrôle(s) préalable(s) en échec, rien n'a été modifié."
        dire "Corrige puis relance la même commande."
        exit 1
    fi
}

prealable_systeme() {
    local fichier="${DECOUVERTE_TEST_OS_RELEASE:-/etc/os-release}"
    local id="" version="" arch=""
    if [[ -r $fichier ]]; then
        # shellcheck source=/dev/null
        id=$(. "$fichier" && printf '%s' "${ID:-}")
        # shellcheck source=/dev/null
        version=$(. "$fichier" && printf '%s' "${VERSION_ID:-}")
    fi
    if command -v dpkg >/dev/null 2>&1; then
        arch=$(dpkg --print-architecture)
    fi
    if [[ $id == "$OS_ID_ATTENDU" && $version == "$OS_VERSION_ATTENDUE" && $arch == "$ARCH_ATTENDUE" ]]; then
        prealable_ok "Système : $id $version $arch"
    else
        prealable_ko "Système non prévu : ${id:-inconnu} ${version:-?} ${arch:-?} (attendu : $OS_ID_ATTENDU $OS_VERSION_ATTENDUE $ARCH_ATTENDUE)" \
            "Réinstalle la VM depuis l'ISO de référence indiquée dans le README."
    fi
}

prealable_espace() {
    local libre
    if [[ -n ${DECOUVERTE_TEST_ESPACE_LIBRE_MO:-} ]]; then
        libre="$DECOUVERTE_TEST_ESPACE_LIBRE_MO"
    else
        libre=$(df --output=avail -BM / /var /opt /usr 2>/dev/null | tail -n +2 | tr -dc '0-9\n' | sort -n | head -n 1)
    fi
    if [[ -z $libre ]]; then
        prealable_avertissement "Espace disque libre : mesure impossible" "Vérifie avec : df -h /"
    elif ((libre < ESPACE_MIN_MO)); then
        prealable_ko "Espace disque libre insuffisant : $libre Mo (minimum $ESPACE_MIN_MO Mo)" \
            "Agrandis le disque de la VM (25 Go conseillés) ou libère de la place : sudo apt-get clean"
    else
        prealable_ok "Espace disque libre : $libre Mo"
    fi
}

prealable_memoire() {
    local cle valeur total_mo=0
    while read -r cle valeur _; do
        if [[ $cle == MemTotal: ]]; then
            total_mo=$((valeur / 1024))
            break
        fi
    done </proc/meminfo
    if ((total_mo < RAM_MIN_MO)); then
        prealable_avertissement "Mémoire : $total_mo Mo, c'est peu (4 Go conseillés)" \
            "Éteins la VM et donne-lui plus de mémoire si la session graphique rame."
    else
        prealable_ok "Mémoire : $total_mo Mo"
    fi
}

prealable_horloge() {
    local maintenant
    maintenant=$(date +%s)
    if ((maintenant < HORLOGE_PLANCHER || maintenant > HORLOGE_PLANCHER + 3 * 365 * 86400)); then
        prealable_ko "Horloge système fausse : $(date '+%F %T')" \
            "Règle l'heure : sudo systemctl restart chrony   (sans réseau ou derrière un proxy : sudo date -s 'AAAA-MM-JJ HH:MM')"
    else
        prealable_ok "Horloge système : $(date '+%F %T')"
    fi
}

prealable_clavier() {
    local disposition=""
    if [[ -r /etc/default/keyboard ]]; then
        # shellcheck source=/dev/null
        disposition=$(. /etc/default/keyboard && printf '%s' "${XKBLAYOUT:-}")
    fi
    if [[ $disposition == fr* ]]; then
        prealable_ok "Clavier : $disposition"
    else
        prealable_avertissement "Clavier : disposition '${disposition:-inconnue}' au lieu de 'fr' (AZERTY)" \
            "Le bootstrap continue. À la fin, corrige avec : sudo decouverte-admin clavier   (te fera aussi choisir de nouveau ton mot de passe)"
    fi
}

miroir_apt() {
    local uri=""
    if [[ -r /etc/apt/sources.list.d/ubuntu.sources ]]; then
        uri=$(sed -n 's/^URIs:[[:space:]]*//p' /etc/apt/sources.list.d/ubuntu.sources | grep -v security | head -n 1 || true)
    fi
    printf '%s' "${uri:-http://archive.ubuntu.com/ubuntu/}"
}

# Rend 0 si l'URL répond. Écrit les en-têtes de la réponse sur la sortie standard.
# Messages de wget en anglais, quelle que soit la langue de la session :
# cause_probable les reconnaît.
sonder_url() {
    LC_ALL=C.UTF-8 timeout --foreground "$SONDE_MAX" wget --prefer-family=IPv4 --server-response --spider --timeout=10 --tries=2 "$1" 2>&1
}

# Après l'échec d'une sonde : une ligne qui nomme la cause, quand la sortie de
# wget ($1) la montre. Rien n'est affiché si la cause n'est pas reconnue.
cause_probable() {
    local sortie="$1" cause="" hote ligne
    if grep -qE 'HTTP/[0-9.]+ 407|Proxy Authentication Required' <<<"$sortie"; then
        cause="le proxy demande un identifiant, ou refuse celui qui est donné."
    elif grep -q 'tunneling failed: Forbidden' <<<"$sortie" \
        || { [[ -n $PROXY ]] && grep -qE 'HTTP/[0-9.]+ 403' <<<"$sortie"; }; then
        cause="le proxy interdit cette adresse."
    elif grep -q 'have a known issuer' <<<"$sortie"; then
        cause="le proxy déchiffre le HTTPS et son certificat n'est pas connu de cette machine (docs/depannage.md, section 3)."
    elif [[ -n $PROXY ]]; then
        # Avec un proxy, wget ne s'adresse qu'à lui : une connexion refusée ou
        # expirée, ou un nom introuvable, sont alors ceux du proxy.
        hote="${PROXY_AFFICHABLE#http://}"
        hote="${hote%%/*}"
        hote="${hote%:*}"
        while IFS= read -r ligne; do
            if [[ $ligne == *"failed: "* || $ligne == *"unable to resolve host address"* ]] \
                && [[ ${ligne,,} == *"${hote,,}"* ]]; then
                cause="le proxy lui-même ne répond pas : vérifie son adresse et son port."
                break
            fi
        done <<<"$sortie"
    fi
    if [[ -n $cause ]]; then
        dire "      Cause probable : $cause"
    fi
}

prealable_reseau() {
    local miroir codename url_test entetes date_http ecart sortie
    miroir=$(miroir_apt)
    # shellcheck source=/dev/null
    codename=$(. /etc/os-release && printf '%s' "${VERSION_CODENAME:-resolute}")
    url_test="${miroir%/}/dists/$codename/InRelease"
    if entetes=$(sonder_url "$url_test"); then
        prealable_ok "Miroir apt joignable : $miroir"
        date_http=$(printf '%s\n' "$entetes" | sed -n 's/^[[:space:]]*Date:[[:space:]]*//p' | tail -n 1)
        if [[ -n $date_http ]] && date_http=$(date -d "$date_http" +%s 2>/dev/null); then
            ecart=$(($(date +%s) - date_http))
            if ((ecart > 43200 || ecart < -43200)); then
                prealable_ko "Horloge décalée de $((ecart / 3600)) h par rapport au miroir apt" \
                    "Règle l'heure : sudo systemctl restart chrony   (sans réseau ou derrière un proxy : sudo date -s 'AAAA-MM-JJ HH:MM')"
            fi
        fi
    else
        journaliser "$entetes"
        prealable_ko "Miroir apt injoignable : $miroir" \
            "Vérifie le réseau de la VM (carte en NAT, câble branché). S'il y a un proxy, ajoute --proxy URL : voir docs/depannage.md, section 3."
        cause_probable "$entetes"
    fi

    if sortie=$(depot_joignable); then
        prealable_ok "Dépôt git joignable : $DEPOT_URL"
    else
        if [[ -n $sortie ]]; then
            journaliser "$sortie"
        fi
        prealable_ko "Dépôt git injoignable : $DEPOT_URL" \
            "Vérifie le réseau. S'il y a un proxy, ajoute --proxy URL : voir docs/depannage.md, section 3."
        cause_probable "$sortie"
    fi
}

# Rend 0 si le dépôt répond. Écrit ce que dit wget sur la sortie standard.
depot_joignable() {
    local reste hote port
    case "$DEPOT_URL" in
        http://* | https://*)
            # Une vraie lecture (GET) et non la sonde « --spider » : celle-ci
            # envoie HEAD, que GitHub refuse sur cette adresse (405).
            LC_ALL=C.UTF-8 timeout --foreground "$SONDE_MAX" wget --prefer-family=IPv4 -O /dev/null --timeout=10 --tries=2 \
                "${DEPOT_URL%/}/info/refs?service=git-upload-pack" 2>&1
            ;;
        git://*)
            reste="${DEPOT_URL#git://}"
            reste="${reste%%/*}"
            hote="${reste%%:*}"
            port=9418
            if [[ $reste == *:* ]]; then
                port="${reste##*:}"
            fi
            # $0 et $1 sont ceux du bash lancé ici : pas d'expansion voulue.
            # shellcheck disable=SC2016
            timeout 5 bash -c 'exec 3<>"/dev/tcp/$0/$1"' "$hote" "$port" 2>/dev/null
            ;;
        *)
            [[ -e ${DEPOT_URL#file://} ]]
            ;;
    esac
}

# --- Étape 2 : verrou dpkg ---------------------------------------------------

# Affiche les verrous apt et dpkg tenus par un autre processus.
verrous_tenus() {
    command -v python3 >/dev/null 2>&1 || return 0
    python3 - /var/lib/dpkg/lock-frontend /var/lib/dpkg/lock /var/lib/apt/lists/lock /var/cache/apt/archives/lock <<'PYTHON'
import fcntl
import sys

for chemin in sys.argv[1:]:
    try:
        fichier = open(chemin, "a")
    except OSError:
        continue
    try:
        fcntl.lockf(fichier, fcntl.LOCK_EX | fcntl.LOCK_NB)
    except OSError:
        print(chemin)
    else:
        fcntl.lockf(fichier, fcntl.LOCK_UN)
    fichier.close()
PYTHON
}

# PID des processus qui tiennent un verrou de dpkg ou d'apt.
detenteurs_des_verrous() {
    lslocks --noheadings --raw --output PID,PATH 2>/dev/null \
        | awk '$2 ~ "^/var/lib/dpkg/lock" || $2 == "/var/lib/apt/lists/lock" || $2 == "/var/cache/apt/archives/lock" { print $1 }' \
        | sort -u
}

# Envoie un signal à ce qui tient le verrou. À n'appeler que si aucun paquet
# n'est en cours d'installation : la mise à jour automatique ne fait alors que
# télécharger, ou attend un réseau qui ne répond pas (derrière un proxy, elle
# peut attendre très longtemps, verrou en main). L'arrêter ne casse rien.
interrompre_les_detenteurs() {
    local signal="$1" pid
    for pid in $(detenteurs_des_verrous); do
        journaliser "signal $signal au processus $pid : $(ps -o args= -p "$pid" 2>/dev/null || true)"
        kill "-$signal" "$pid" 2>/dev/null || true
    done
}

liberer_verrou_dpkg() {
    local unite attente=0 tenus sans_dpkg=0
    REMEDE="Une mise à jour est peut-être encore en cours. Attends quelques minutes, ou redémarre la VM, puis relance la même commande."

    # Les minuteurs d'abord, pour que rien ne démarre pendant l'installation.
    for unite in apt-daily.timer apt-daily-upgrade.timer; do
        executer systemctl stop "$unite" || true
    done

    tenus=$(verrous_tenus)
    if [[ -n $tenus ]]; then
        dire "  Une mise à jour automatique est en cours : arrêt propre demandé, patience."
        journaliser "verrous tenus : $tenus"
        executer bash -c "ps -eo pid,etimes,args --sort=etimes | grep -E '[a]pt|[d]pkg|[u]nattended|[p]ackagekit'" || true
        # systemctl stop laisse le paquet en cours se terminer avant de rendre la main.
        for unite in apt-daily.service apt-daily-upgrade.service packagekit.service; do
            executer timeout "$VERROU_ATTENTE_MAX" systemctl stop "$unite" || true
        done
    fi

    while tenus=$(verrous_tenus) && [[ -n $tenus ]]; do
        if ((attente >= VERROU_ATTENTE_MAX)); then
            dire "  KO  Le verrou dpkg est toujours tenu après $VERROU_ATTENTE_MAX secondes."
            executer bash -c "ps -eo pid,etimes,args --sort=etimes | grep -E '[a]pt|[d]pkg|[u]nattended|[p]ackagekit'" || true
            return 1
        fi
        # Un paquet en cours d'installation (dpkg tourne) : on attend. Sinon, au
        # deuxième relevé de suite sans dpkg, arrêt demandé à ce qui tient le
        # verrou, puis arrêt forcé quinze secondes plus tard.
        if pgrep -x dpkg >/dev/null 2>&1; then
            sans_dpkg=0
        else
            sans_dpkg=$((sans_dpkg + 1))
        fi
        if ((sans_dpkg == 2)); then
            dire "  La mise à jour automatique n'installe rien (elle télécharge, ou attend le réseau) : je l'arrête."
            interrompre_les_detenteurs TERM
        elif ((sans_dpkg >= 5 && sans_dpkg % 5 == 0)); then
            interrompre_les_detenteurs KILL
        fi
        if ((attente % 30 == 0)); then
            dire "  Verrou dpkg occupé, j'attends qu'il se libère ($attente s sur $VERROU_ATTENTE_MAX au plus)..."
        fi
        sleep 5
        attente=$((attente + 5))
    done

    # Remise en état si une installation a été interrompue.
    executer dpkg --configure -a
    dire "  OK  Aucune mise à jour en cours, dpkg est en état."
}

# --- Étapes 3 et 4 : apt -----------------------------------------------------

apt_get() {
    executer apt-get -y -q \
        -o DPkg::Lock::Timeout=300 \
        -o Acquire::Retries=3 \
        -o Dpkg::Options::=--force-confold \
        "$@"
}

mettre_a_jour_index() {
    local essai
    REMEDE="Le miroir apt ne répond pas correctement. Vérifie le réseau ou le proxy (--proxy URL), puis relance la même commande."
    for essai in 1 2 3; do
        if apt_get -o APT::Update::Error-Mode=any update; then
            dire "  OK  Index des paquets à jour."
            return 0
        fi
        if ((essai < 3)); then
            dire "  Essai $essai sur 3 en échec, nouvelle tentative dans 10 secondes..."
            sleep 10
        else
            dire "  Essai 3 sur 3 en échec."
        fi
    done
    return 1
}

installer_outils() {
    REMEDE="L'installation de git et d'ansible-core a échoué. Regarde la fin du journal, puis relance la même commande."
    apt_get install --no-install-recommends git ansible-core
    dire "  OK  $(git --version), ansible-core $(ansible --version | sed -n '1s/.*core \([0-9.]*\).*/\1/p')"
}

# --- Étape 5 : dépôt -----------------------------------------------------------

recuperer_depot() {
    REMEDE="Le dépôt $DEPOT_URL (référence $DEPOT_REF) n'a pas pu être récupéré. Vérifie le réseau ou le proxy, puis relance la même commande."
    install -d -m 0700 -o root -g root "$DESTINATION"
    if [[ ! -d $DESTINATION/.git ]]; then
        executer git -c init.defaultBranch=main -C "$DESTINATION" init -q
    fi
    if git -C "$DESTINATION" remote get-url origin >/dev/null 2>&1; then
        executer git -C "$DESTINATION" remote set-url origin "$DEPOT_URL"
    else
        executer git -C "$DESTINATION" remote add origin "$DEPOT_URL"
    fi
    executer git -C "$DESTINATION" fetch --quiet --depth 1 --force origin "$DEPOT_REF"
    executer git -C "$DESTINATION" checkout --quiet --force --detach FETCH_HEAD
    executer git -C "$DESTINATION" clean -fdq
    chmod -R go-rwx "$DESTINATION"
    COMMIT=$(git -C "$DESTINATION" rev-parse --short HEAD)
    dire "  OK  Dépôt en place dans $DESTINATION (commit $COMMIT)."
}

# --- Étape 6 : Ansible ---------------------------------------------------------

lancer_playbook() {
    local parametres="$TRAVAIL/parametres.json" sortie="$TRAVAIL/ansible.log" code=0
    REMEDE="Une tâche de configuration a échoué. Son nom et son message sont dans les dernières lignes du journal."
    install -d -m 0700 -o root -g root "$TRAVAIL"

    # Les paramètres passent par un fichier réservé à root, pas par la ligne de commande.
    PRENOM="$PRENOM" MOT_DE_PASSE="$MOT_DE_PASSE" VARS_EN_PLUS="${DECOUVERTE_ANSIBLE_VARS:-}" \
        python3 - "$parametres" <<'PYTHON'
import json
import os
import sys

parametres = {
    "decouverte_prenom": os.environ["PRENOM"],
    "decouverte_mot_de_passe": os.environ["MOT_DE_PASSE"],
}
en_plus = os.environ.get("VARS_EN_PLUS", "")
if en_plus:
    with open(en_plus, encoding="utf-8") as fichier:
        parametres.update(json.load(fichier))
descripteur = os.open(sys.argv[1], os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600)
with os.fdopen(descripteur, "w", encoding="utf-8") as fichier:
    json.dump(parametres, fichier)
PYTHON

    journaliser "+ ansible-playbook -i localhost, site.yml"
    (
        cd "$DESTINATION"
        ANSIBLE_CONFIG="$DESTINATION/ansible.cfg" ANSIBLE_FORCE_COLOR=0 \
            ansible-playbook -i localhost, site.yml -e "@$parametres"
    ) >"$sortie" 2>&1 || code=$?
    if [[ -n $PROXY_IDENTIFIANT ]]; then
        sans_identifiant <"$sortie" >"$sortie.filtre"
        mv "$sortie.filtre" "$sortie"
    fi
    cat "$sortie" >>"$JOURNAL"
    RECAP_ANSIBLE=$(grep -E '^localhost[[:space:]]*:' "$sortie" | tail -n 1 || true)
    if ((code != 0)); then
        dire "  KO  Ansible a échoué (code $code)."
        grep -B 2 -A 12 -E '^(fatal|failed):' "$sortie" | tail -n 30 | sed 's/^/      | /' || true
        return "$code"
    fi
    dire "  OK  Configuration appliquée ($(printf '%s' "$RECAP_ANSIBLE" | grep -oE 'changed=[0-9]+' || echo 'changed=?'))."
}

# --- Étapes 7 et 8 : vérification, nettoyage ------------------------------------

verifier_machine() {
    local code=0 nb_ok nb_ko
    # Sans le proxy : la vérification ne sort pas de la machine.
    SORTIE_VERIFICATION=$(env -u http_proxy -u https_proxy -u HTTP_PROXY -u HTTPS_PROXY \
        /usr/local/sbin/decouverte-admin verifier 2>&1) || code=$?
    printf '%s\n' "$SORTIE_VERIFICATION" >>"$JOURNAL"
    nb_ok=$(printf '%s\n' "$SORTIE_VERIFICATION" | grep -c '^OK  ' || true)
    nb_ko=$(printf '%s\n' "$SORTIE_VERIFICATION" | grep -c '^KO  ' || true)
    # Une vérification interrompue (code non nul sans ligne KO, ou pas de ligne
    # finale) ne doit jamais passer pour un bilan vert.
    if ! printf '%s\n' "$SORTIE_VERIFICATION" | grep -q '^BILAN : ' || { ((code != 0)) && ((nb_ko == 0)); }; then
        SORTIE_VERIFICATION+=$'\n'"KO  vérification : interrompue avant la fin (code $code), voir le journal"
        nb_ko=$((nb_ko + 1))
    fi
    if ((nb_ko == 0)); then
        dire "  OK  $nb_ok contrôles passés."
    else
        dire "  KO  $nb_ko contrôle(s) en échec (détail dans le bilan)."
    fi
}

nettoyer() {
    rm -rf "$TRAVAIL" /root/.ansible
    executer apt-get clean || true
    chown -R root:root "$DESTINATION"
    chmod -R go-rwx "$DESTINATION"
    chmod 0600 "$JOURNAL"
    dire "  OK  Fichiers temporaires supprimés, dépôt et journal réservés à root."
}

bilan() {
    local composant nb_ko nb_ko_total=0 duree absents="" rang
    dire ""
    dire "================ BILAN ================"
    while read -r composant; do
        [[ -n $composant ]] || continue
        nb_ko=$(printf '%s\n' "$SORTIE_VERIFICATION" | grep -c "^KO  $composant : " || true)
        if ((nb_ko == 0)); then
            dire "OK  $composant"
        else
            dire "KO  $composant"
            printf '%s\n' "$SORTIE_VERIFICATION" | grep "^KO  $composant : " | sed 's/^KO  [^:]* : /      - /' | while read -r ligne; do dire "    $ligne"; done
            nb_ko_total=$((nb_ko_total + nb_ko))
        fi
    done < <(printf '%s\n' "$SORTIE_VERIFICATION" | sed -n 's/^\(OK\|KO\)  \([^:]*\) : .*/\2/p' | awk '!vu[$0]++')

    if [[ -z $SORTIE_VERIFICATION ]] || ! printf '%s\n' "$SORTIE_VERIFICATION" | grep -q '^OK '; then
        dire "KO  vérification : aucun résultat"
        nb_ko_total=$((nb_ko_total + 1))
    fi

    if [[ -r /var/lib/decouverte/paquets-optionnels-absents ]]; then
        absents=$(tr '\n' ' ' </var/lib/decouverte/paquets-optionnels-absents)
    fi
    if [[ -n ${absents// /} ]]; then
        dire "!!  paquets optionnels non installés : $absents"
    fi
    for ((rang = 0; rang < ${#AVERTISSEMENTS[@]}; rang += 2)); do
        dire "!!  ${AVERTISSEMENTS[rang]}"
        dire "    -> ${AVERTISSEMENTS[rang + 1]}"
    done

    duree=$(($(date +%s) - DEBUT))
    dire "Ansible : ${RECAP_ANSIBLE:-pas de récapitulatif}"
    dire "Commit : $COMMIT    Durée : $((duree / 60)) min $((duree % 60)) s"
    dire ""
    if ((nb_ko_total == 0)); then
        dire "BILAN : OK. La machine est prête. Ferme ta session : le stagiaire choisit son prénom sur l'écran de connexion."
        exit 0
    fi
    dire "BILAN : KO. $nb_ko_total contrôle(s) en échec. Voir docs/depannage.md, corriger, puis relancer la même commande."
    exit 1
}

# Un groupe entre accolades : si cette ligne est coupée, bash refuse tout le fichier.
# shellcheck disable=SC2317
{ principal "$@"; exit "$?"; }
