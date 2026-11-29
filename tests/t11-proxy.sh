# T11 et T11P : le bootstrap derrière un proxy. Fichier sourcé par run-all.sh.
#
# Le montage : tests/proxy-lab.py tourne sur la machine de dev, en trois
# exemplaires (ouvert, avec identifiant, qui déchiffre le HTTPS). La cible les
# voit sur sa propre boucle locale, par des tunnels SSH inverses de plus. Sa
# sortie directe vers Internet est coupée (couper_internet) : seul le proxy
# sort, et c'est prouvé avant chaque cas.
#
#   T11   dans le cycle, sur trois cibles propres : l'arbre de travail avec
#         --proxy puis avec le proxy de l'environnement ; les refus et leur
#         ligne « Cause probable » ; le dépôt public en https à travers le
#         proxy (méthode CONNECT), puis un proxy à identifiant, exporté dans un
#         shell root.
#   T11P  hors cycle, après une publication (TESTS=T11P) : les deux lignes de
#         docs/depannage.md, section 3, adresses publiques, sur cible propre.
#
# Ce que T11 ne prouve pas : le proxy du jour J. Celui du lab relaie tout, ne
# connaît que l'identification Basic, et la cible le joint par une adresse et
# non par un nom.
#
# Utilise attendu_refus (t09-prealables.sh), depot_public, commit_publie et
# commit_installe (tp-publication.sh). TUNNELS_EN_PLUS est lue par lib.sh.
# shellcheck shell=bash disable=SC2034

# Ports sur la boucle locale, des deux côtés du tunnel.
PORT_PROXY=18128           # proxy ouvert
PORT_PROXY_STRICT=18129    # exige un identifiant
PORT_PROXY_DECHIFFRE=18130 # déchiffre le HTTPS avec un certificat inconnu
PORT_PROXY_FERME=18127     # rien n'y écoute : le proxy injoignable
T11_MANDATAIRE="http://127.0.0.1:$PORT_PROXY"
# Faux identifiant, tiré à chaque cycle : le mot de passe n'est écrit nulle
# part dans le dépôt, et il est recherché ensuite sur la cible.
PROXY_NOM=lab
PROXY_MOT_DE_PASSE="Sesame${RANDOM}Lab${RANDOM}"
PROXY_FAUX_MOT_DE_PASSE="Faux${RANDOM}Mot${RANDOM}"
# Un refus doit arriver vite : le tuteur n'a que l'écran pour savoir si ça avance.
T11_REFUS_MAX_S=90
# Les quatre causes que le bootstrap sait nommer après l'échec d'une sonde.
T11_CAUSE_IDENTIFIANT="le proxy demande un identifiant, ou refuse celui qui est donné."
T11_CAUSE_INTERDIT="le proxy interdit cette adresse."
T11_CAUSE_CERTIFICAT="le proxy déchiffre le HTTPS et son certificat n'est pas connu de cette machine (docs/depannage.md, section 3)."
T11_CAUSE_INJOIGNABLE="le proxy lui-même ne répond pas : vérifie son adresse et son port."

declare -A PID_PROXY=()
PROXY_ARRET_PROPRE=oui
# Le test en cours, pour les résultats des fonctions communes : T11 ou T11P.
T11_TEST=T11
T11_DOSSIER=""
T11_MIROIR_HOTE=""
T11_SONDE=""
T11_NB_CAS=0
T11_NB_PREUVES=0
T11_NB_MIROIR=0
T11_NB_PAQUETS=0

# --- Les proxys de lab, sur la machine de dev ---------------------------------

# proxy_lancer <port> [options de proxy-lab.py] : journal des requêtes dans
# proxy-lab-<port>.log, messages de service dans proxy-lab-<port>.err.
proxy_lancer() {
    local port="$1"
    shift
    : >"$SORTIES/proxy-lab-$port.log"
    # Comme les serveurs du dépôt : pas d'héritage du verrou du cycle (descripteur 9).
    python3 -B "$RACINE/tests/proxy-lab.py" --port "$port" --journal "$SORTIES/proxy-lab-$port.log" "$@" \
        >"$SORTIES/proxy-lab-$port.err" 2>&1 9>&- &
    PID_PROXY[$port]=$!
    # Le proxy annonce lui-même qu'il écoute : une sonde du port serait trompée
    # par un vieux proxy resté là.
    for _ in $(seq 50); do
        if grep -qF "en écoute sur 127.0.0.1:$port " "$SORTIES/proxy-lab-$port.err" 2>/dev/null; then
            return 0
        fi
        kill -0 "${PID_PROXY[$port]}" 2>/dev/null || break
        sleep 0.1
    done
    echo "KO  Le proxy de lab n'a pas démarré sur le port $port (voir proxy-lab-$port.err)." >&2
    return 1
}

# proxy_demarrer <hôte du dépôt public> : les trois proxys, et leurs tunnels.
proxy_demarrer() {
    local hote="$1"
    proxy_arreter
    T11_DOSSIER=$(mktemp -d)
    # Certificat jetable au nom du dépôt, signé par personne : la cible ne peut
    # pas le connaître, comme celui d'un proxy d'entreprise qui déchiffre.
    openssl req -x509 -newkey rsa:2048 -nodes -days 2 -subj "/CN=$hote" -addext "subjectAltName=DNS:$hote" \
        -keyout "$T11_DOSSIER/cle.pem" -out "$T11_DOSSIER/certificat.pem" >"$SORTIES/proxy-lab-certificat.err" 2>&1 || return 1
    cat "$T11_DOSSIER/certificat.pem" "$T11_DOSSIER/cle.pem" >"$T11_DOSSIER/certificat-et-cle.pem"
    proxy_lancer "$PORT_PROXY" || return 1
    proxy_lancer "$PORT_PROXY_STRICT" --identifiants "$PROXY_NOM:$PROXY_MOT_DE_PASSE" || return 1
    proxy_lancer "$PORT_PROXY_DECHIFFRE" --dechiffrer "$T11_DOSSIER/certificat-et-cle.pem" || return 1
    TUNNELS_EN_PLUS=(
        -R "$PORT_PROXY:127.0.0.1:$PORT_PROXY"
        -R "$PORT_PROXY_STRICT:127.0.0.1:$PORT_PROXY_STRICT"
        -R "$PORT_PROXY_DECHIFFRE:127.0.0.1:$PORT_PROXY_DECHIFFRE"
    )
}

# Arrête les proxys. PROXY_ARRET_PROPRE passe à « non » si l'un d'eux rend un
# code non nul (journal incomplet, proxy déjà mort). Appelée aussi par
# run-all.sh à la fin du cycle, quoi qu'il arrive.
proxy_arreter() {
    local port code
    PROXY_ARRET_PROPRE=oui
    for port in "${!PID_PROXY[@]}"; do
        code=0
        kill "${PID_PROXY[$port]}" 2>/dev/null || true
        wait "${PID_PROXY[$port]}" 2>/dev/null || code=$?
        if ((code != 0)); then
            PROXY_ARRET_PROPRE=non
        fi
    done
    PID_PROXY=()
    TUNNELS_EN_PLUS=()
    if [[ -n $T11_DOSSIER ]]; then
        rm -rf "$T11_DOSSIER"
        T11_DOSSIER=""
    fi
}

# proxy_au_repos <port> : attend que le proxy n'ait plus de connexion en cours.
# Un tunnel CONNECT ne s'inscrit au journal qu'à sa fermeture.
proxy_au_repos() {
    local port="$1" messages="$SORTIES/proxy-lab-$1.err" avant
    [[ -n ${PID_PROXY[$port]:-} ]] || return 0
    for _ in $(seq 60); do
        avant=$(wc -l <"$messages")
        kill -USR1 "${PID_PROXY[$port]}" 2>/dev/null || return 0
        sleep 0.25
        if [[ $(tail -n "+$((avant + 1))" "$messages") == *"connexions en cours : 0"* ]]; then
            return 0
        fi
    done
    echo "Le proxy de lab du port $port a encore des connexions en cours après 15 secondes." >&2
}

# proxy_repere <port> : nombre de lignes déjà au journal, à relever avant un cas.
proxy_repere() {
    wc -l <"$SORTIES/proxy-lab-$1.log"
}

# proxy_extrait <port> <repère> <nom de sortie> : une fois le proxy au repos,
# les lignes écrites depuis le repère vont dans <nom>.proxy.log, et leur résumé
# (nombre, méthode, hôte, port, code) à la suite de la sortie du bootstrap.
proxy_extrait() {
    local port="$1" repere="$2" nom="$3"
    proxy_au_repos "$port"
    tail -n "+$((repere + 1))" "$SORTIES/proxy-lab-$port.log" >"$SORTIES/$nom.proxy.log"
    {
        echo
        echo "--- journal du proxy de lab pendant ce bootstrap (nombre, méthode, hôte, port, code)"
        awk '{ n[$2 " " $3 " " $4 " " $5]++ } END { for (cle in n) printf "%6d  %s\n", n[cle], cle }' \
            "$SORTIES/$nom.proxy.log" | sort -k 2
    } >>"$SORTIES/$nom.txt"
    # Preuves du passage d'apt : requêtes réussies vers le miroir, paquets téléchargés.
    T11_NB_MIROIR=$(journal_compter "$nom" 'GET|HEAD' "${T11_MIROIR_HOTE//./[.]}" '200|206|304')
    T11_NB_PAQUETS=$(journal_compter "$nom" 'GET' '.*' '200|206' '[.]deb$')
}

# Champs du journal : date méthode hôte port code octets durée_ms détail.
# journal_compter <nom de sortie> <méthodes> <hôtes> <codes> [fin du détail]
# Chaque critère est une expression régulière étendue, sans ancre.
journal_compter() {
    awk -v m="^($2)\$" -v h="^($3)\$" -v c="^($4)\$" -v d="${5:-}" \
        '$2 ~ m && $3 ~ h && $5 ~ c && (d == "" || $8 ~ d) { n++ } END { print n + 0 }' "$SORTIES/$1.proxy.log"
}

# --- La cible : miroir, coupure, traces ---------------------------------------

# Miroir apt de la cible, choisi comme le fait bootstrap.sh, et adresse de sa sonde.
t11_relever_miroir() {
    local adresses miroir nom_de_version
    adresses=$(cible "sed -n 's/^URIs:[[:space:]]*//p' /etc/apt/sources.list.d/ubuntu.sources" || true)
    miroir=$(printf '%s\n' "$adresses" | tr ' ' '\n' | awk '/^http/ && !/security/ && !vu { print; vu = 1 }')
    miroir="${miroir:-http://archive.ubuntu.com/ubuntu/}"
    # shellcheck disable=SC2016
    nom_de_version=$(cible '. /etc/os-release && printf %s "$VERSION_CODENAME"' || true)
    T11_SONDE="${miroir%/}/dists/${nom_de_version:-resolute}/InRelease"
    T11_MIROIR_HOTE="${miroir#*://}"
    T11_MIROIR_HOTE="${T11_MIROIR_HOTE%%/*}"
    T11_MIROIR_HOTE="${T11_MIROIR_HOTE%%:*}"
}

# Coupe la sortie directe de la cible. À refaire après chaque remise à zéro.
t11_couper() {
    retablir_internet >/dev/null 2>&1 || true
    couper_internet
}

# Variante de la coupure : les noms se résolvent encore, mais rien d'autre ne
# sort et les paquets sont jetés en silence. C'est le réseau d'entreprise le
# plus lent à dire non : wget attend sur chaque adresse du miroir.
t11_couper_sauf_les_noms() {
    retablir_internet >/dev/null 2>&1 || true
    cible_script <<'EOF'
sudo nft -f - <<'NFT'
table inet lab_coupure {
    chain sortie {
        type filter hook output priority 0; policy drop;
        oifname "lo" accept
        ct state established,related accept
        udp dport 53 accept
        tcp dport 53 accept
    }
}
NFT
EOF
}

# t11_isolee <cas> : la preuve, juste avant un cas, que seul le proxy sort. Sans
# proxy le miroir ne répond pas, par le proxy il répond. Sans cette preuve, un
# bilan vert ne dirait rien du proxy. Rend 1, avec un KO, si elle manque.
t11_isolee() {
    local cas="$1" releve direct par_proxy
    T11_NB_CAS=$((T11_NB_CAS + 1))
    releve=$(cible_tunnel "timeout 10 wget -q --spider --timeout=3 --tries=1 $T11_SONDE; echo direct=\$?; http_proxy=$T11_MANDATAIRE wget -q --spider --timeout=20 --tries=1 $T11_SONDE; echo proxy=\$?" 2>&1 || true)
    direct=$(sed -n 's/^direct=//p' <<<"$releve")
    par_proxy=$(sed -n 's/^proxy=//p' <<<"$releve")
    echo "avant « $cas » : accès direct au miroir, code ${direct:-?} (un échec est attendu) ; par le proxy, code ${par_proxy:-?} (0 attendu)" \
        >>"$SORTIES/T11-coupure.txt"
    if [[ $direct =~ ^[1-9][0-9]*$ && $par_proxy == 0 ]]; then
        T11_NB_PREUVES=$((T11_NB_PREUVES + 1))
        return 0
    fi
    resultat "$T11_TEST" KO "$cas : cas non joué, la coupure d'Internet n'est pas prouvée (accès direct au miroir : code ${direct:-?}, par le proxy : code ${par_proxy:-?})"
    return 1
}

# t11_motif <mot> : le mot, écrit en expression régulière qui ne se trouve pas
# elle-même (première lettre entre crochets). Une recherche lancée par sudo est
# recopiée dans le journal du système : elle ne doit pas s'y retrouver.
t11_motif() {
    printf '[%s]%s' "${1:0:1}" "${1:1}"
}

# t11_traces <motif> : sur la cible, les fichiers de configuration et de travail
# qui contiennent le motif (expression régulière étendue), les processus qui le
# portent dans leur environnement, et l'environnement de systemd. Si le motif
# n'est nulle part, la seule ligne affichée est celle de la fin.
T11_SANS_TRACE="recherche terminée"
t11_traces() {
    {
        printf 'motif=%q\n' "$1"
        cat <<'EOF'
# Hors des documents du dépôt cloné : un rapport de tests publié cite l'adresse
# du proxy de lab, ce n'est pas un réglage de la machine.
sudo grep -rIlE -D skip -e "$motif" /etc /root /home /opt /srv /usr/local /var/lib/decouverte \
    /var/spool /var/tmp /tmp /run </dev/null 2>/dev/null | grep -v '^/opt/decouverte/docs/' | sed 's/^/fichier : /'
sudo grep -laE -e "$motif" /proc/[0-9]*/environ </dev/null 2>/dev/null | while read -r fichier; do
    numero=${fichier#/proc/}
    numero=${numero%/environ}
    printf 'processus : %s (%s)\n' "$numero" "$(cat "/proc/$numero/comm" 2>/dev/null)"
done
systemctl show-environment | grep -E -e "$motif" | sed 's/^/systemd : /'
echo "recherche terminée"
EOF
    } | cible_script
}

# t11_lisible_par_stagiaire <motif> : ce que le compte stagiaire peut lire et
# qui contient le motif, fichiers et journal du système (il est du groupe adm).
# Un témoin, passé exprès par une ligne de commande de sudo, prouve que la
# recherche trouve ce qui s'y trouve. Si le motif n'est nulle part, deux
# lignes : le nombre de fichiers puis de lignes du journal qui ont le témoin.
t11_lisible_par_stagiaire() {
    local motif="$1" temoin
    temoin=$(t11_motif "Temoin${RANDOM}Lab${RANDOM}")
    cible "sudo true ${temoin//[][]/}" || true
    cible_script 2>/dev/null <<EOF || true
nb_temoin=0
while read -r fichier; do
    if sudo grep -qE -e "$motif" "\$fichier" </dev/null; then
        echo "fichier lisible par le stagiaire, avec le mot de passe du proxy : \$fichier"
    fi
    if sudo grep -qE -e "$temoin" "\$fichier" </dev/null; then
        nb_temoin=\$((nb_temoin + 1))
    fi
done < <(sudo su - stagiaire -c 'grep -rIlE -D skip -e "$motif" -e "$temoin" /etc /home /opt /srv /usr/local /var /tmp /run /dev/shm 2>/dev/null' </dev/null)
echo "fichiers lus par le stagiaire : \$nb_temoin avec le témoin"
echo "journal du système lu par le stagiaire : \$(sudo su - stagiaire -c 'journalctl --no-pager -q 2>/dev/null | grep -cE -e "$temoin"' </dev/null) ligne(s) avec le témoin, \$(sudo su - stagiaire -c 'journalctl --no-pager -q 2>/dev/null | grep -cE -e "$motif"' </dev/null) avec le mot de passe du proxy"
EOF
}

# t11_apres <libellé> <nom de sortie> <adresse du proxy, en motif> : après un
# bootstrap réussi, rien du proxy ne doit rester sur la machine, et la mission 8
# doit marcher dans la session du stagiaire.
t11_apres() {
    local libelle="$1" sortie="$SORTIES/$2.txt" motif="$3" traces session environnement nb_pages
    traces=$(t11_traces "$motif" 2>&1 || true)
    session=$(en_stagiaire 'env' 2>/dev/null || true)
    environnement=$(grep -i proxy <<<"$session" || true)
    # Mission 8, telle que l'indice la donne. La page contient un code : elle
    # n'est ni affichée ni gardée.
    nb_pages=$(en_stagiaire 'curl -s --max-time 5 http://localhost:8080' 2>/dev/null | grep -c "Le code de la mission 8 est" || true)
    {
        echo "--- fichiers, processus et environnement de systemd qui portent l'adresse du proxy ($motif)"
        printf '%s\n' "$traces"
        echo "--- variables de proxy dans une session du stagiaire ($(grep -c . <<<"$session") variables lues)"
        printf '%s\n' "${environnement:-aucune}"
        echo "--- mission 8 : curl http://localhost:8080 dans une session du stagiaire"
        echo "lignes « Le code de la mission 8 est » : $nb_pages"
    } >"$sortie"
    if [[ $traces == "$T11_SANS_TRACE" && -z $environnement && $session == *"HOME=/home/stagiaire"* ]]; then
        resultat T11 OK "$libelle : aucun réglage de proxy laissé sur la machine (ni fichier, ni processus, ni systemd, ni session du stagiaire)"
    else
        resultat T11 KO "$libelle : il reste un réglage de proxy sur la machine (voir $2.txt)"
    fi
    if [[ $nb_pages == 1 ]]; then
        resultat T11 OK "$libelle : mission 8, la session du stagiaire lit la page de http://localhost:8080"
    else
        resultat T11 KO "$libelle : mission 8, curl http://localhost:8080 ne rend pas la page dans la session du stagiaire (voir $2.txt)"
    fi
}

# --- T11 : les refus (cible propre, rien ne doit être modifié) --------------------

# t11_nb_causes <nom de sortie> <cause> : nombre de sondes en échec suivies de
# leur remède puis de cette cause, à la lettre et dans cet ordre.
t11_nb_causes() {
    awk -v attendue="      Cause probable : $2" '
        /^  KO  (Miroir apt|Dépôt git) injoignable : / { etat = 1; next }
        etat == 1 && /^      -> / { etat = 2; next }
        etat == 2 && $0 == attendue { n++ }
        { etat = 0 }
        END { print n + 0 }' "$SORTIES/$1.txt"
}

# t11_refus <nom de sortie> <libellé> <cause> <sondes en échec> <variables> [options] :
# un bootstrap qui doit être refusé au premier contrôle, avec la cause nommée
# sous chaque sonde en échec (2 : miroir et dépôt ; 1 : dépôt seul, miroir joint).
t11_refus() {
    local nom="$1" libelle="$2" cause="$3" nb_attendu="$4" variables="$5" code=0 nb_causes nb_lignes nb_ko
    shift 5
    t11_isolee "$libelle" || return 1
    lancer_bootstrap "$nom" "$variables" "$@" || code=$?
    nb_causes=$(t11_nb_causes "$nom" "$cause")
    nb_lignes=$(grep -c "Cause probable" "$SORTIES/$nom.txt" || true)
    nb_ko=$(grep -c '^  KO  ' "$SORTIES/$nom.txt" || true)
    if [[ $code == 1 ]] && grep -qF "rien n'a été modifié" "$SORTIES/$nom.txt" \
        && ((nb_causes == nb_attendu && nb_lignes == nb_attendu && nb_ko == nb_attendu)); then
        resultat T11 OK "$libelle : refus propre (code 1) en ${DUREE} s, $nb_ko sonde(s) en échec, chacune suivie de « Cause probable : $cause »"
    else
        resultat T11 KO "$libelle : code $code au lieu de 1, ou $nb_causes ligne(s) « Cause probable : $cause » sous $nb_ko sonde(s) en échec, pour $nb_attendu attendue(s) (voir $nom.txt)"
        return 1
    fi
}

# Cible propre. $1 : adresse https du dépôt public (les deux sondes sont alors
# celles du jour J : le miroir en http, le dépôt en https).
t11_refus_attendus() {
    local adresse="$1" depot="DECOUVERTE_REPO_URL=$1" code remede nb_407
    titre "T11 : refus attendus derrière un proxy (cible propre)"

    # Sans proxy sur ce réseau, où plus rien ne sort, pas même les questions de
    # noms : le refus doit nommer l'option, sans se faire attendre.
    if t11_isolee "sans proxy"; then
        code=0
        lancer_bootstrap T11-sans-proxy "$depot" --prenom "$PRENOM_TEST" || code=$?
        remede=$(awk '/Miroir apt injoignable/ { getline; print; exit }' "$SORTIES/T11-sans-proxy.txt" || true)
        if [[ $code == 1 && $remede == *"--proxy"* ]] && grep -qF "rien n'a été modifié" "$SORTIES/T11-sans-proxy.txt" \
            && grep -qF "Dépôt git injoignable : $adresse" "$SORTIES/T11-sans-proxy.txt" \
            && ! grep -q "Cause probable" "$SORTIES/T11-sans-proxy.txt"; then
            resultat T11 OK "sans proxy : refus propre (code 1), miroir et dépôt injoignables, le remède nomme --proxy, aucune cause inventée"
        else
            resultat T11 KO "sans proxy : code $code au lieu de 1, remède sans --proxy, ou ligne « Cause probable » de trop (voir T11-sans-proxy.txt)"
        fi
        if ((DUREE <= T11_REFUS_MAX_S)); then
            resultat T11 OK "sans proxy : refus en ${DUREE} s, pour $T11_REFUS_MAX_S s au plus"
        else
            resultat T11 KO "sans proxy : le refus se fait attendre ${DUREE} s ($T11_REFUS_MAX_S s au plus)"
        fi
    fi

    # Faute de frappe dans le port : rien n'écoute à cette adresse.
    t11_refus T11-proxy-injoignable "proxy injoignable (mauvais port)" "$T11_CAUSE_INJOIGNABLE" 2 "$depot" \
        --proxy "http://127.0.0.1:$PORT_PROXY_FERME" --prenom "$PRENOM_TEST" || true

    # Le proxy exige un identifiant, celui qui est donné est faux : réponse 407.
    # Le faux mot de passe ne doit pas être affiché. (Il passe ici par --proxy,
    # ce que la documentation interdit pour un vrai mot de passe.)
    if t11_refus T11-identifiant-refuse "proxy qui refuse l'identifiant (407)" "$T11_CAUSE_IDENTIFIANT" 2 "$depot" \
        --proxy "http://$PROXY_NOM:$PROXY_FAUX_MOT_DE_PASSE@127.0.0.1:$PORT_PROXY_STRICT" --prenom "$PRENOM_TEST"; then
        proxy_au_repos "$PORT_PROXY_STRICT"
        nb_407=$(awk '$5 == 407' "$SORTIES/proxy-lab-$PORT_PROXY_STRICT.log" | wc -l)
        if ((nb_407 >= 2)) && ! grep -qF -- "$PROXY_FAUX_MOT_DE_PASSE" "$SORTIES/T11-identifiant-refuse.txt" \
            && grep -qxF "Proxy : http://127.0.0.1:$PORT_PROXY_STRICT (option --proxy, identifiant non affiché)" "$SORTIES/T11-identifiant-refuse.txt" \
            && [[ $(cible "sudo grep -cE -e '$(t11_motif "$PROXY_FAUX_MOT_DE_PASSE")' /var/log/decouverte-bootstrap.log" || true) == 0 ]]; then
            resultat T11 OK "proxy qui refuse l'identifiant : $nb_407 réponses 407 au journal du proxy, et le mot de passe donné n'est ni à l'écran ni dans le journal du bootstrap (adresse affichée sans identifiant)"
        else
            resultat T11 KO "proxy qui refuse l'identifiant : $nb_407 réponse(s) 407 au journal du proxy, ou mot de passe affiché ou journalisé (voir T11-identifiant-refuse.txt)"
        fi
    fi

    # Le proxy répond, mais interdit l'adresse du dépôt (ici une adresse de
    # documentation, que le proxy de lab ne relaie pas) : réponse 403.
    if t11_refus T11-adresse-interdite "proxy qui interdit l'adresse du dépôt (403)" "$T11_CAUSE_INTERDIT" 1 \
        "DECOUVERTE_REPO_URL=https://192.0.2.1/depot.git" --proxy "$T11_MANDATAIRE" --prenom "$PRENOM_TEST"; then
        if grep -q "^  OK  Miroir apt joignable" "$SORTIES/T11-adresse-interdite.txt"; then
            resultat T11 OK "proxy qui interdit l'adresse du dépôt : le miroir, lui, est joint par le proxy"
        else
            resultat T11 KO "proxy qui interdit l'adresse du dépôt : le miroir n'est pas joint par le proxy (voir T11-adresse-interdite.txt)"
        fi
    fi

    # Le proxy déchiffre le HTTPS : le miroir (http) passe, le dépôt (https) est
    # refusé par wget, qui ne connaît pas le certificat présenté.
    if t11_refus T11-https-dechiffre "proxy qui déchiffre le HTTPS" "$T11_CAUSE_CERTIFICAT" 1 "$depot" \
        --proxy "http://127.0.0.1:$PORT_PROXY_DECHIFFRE" --prenom "$PRENOM_TEST"; then
        proxy_au_repos "$PORT_PROXY_DECHIFFRE"
        if grep -q "^  OK  Miroir apt joignable" "$SORTIES/T11-https-dechiffre.txt" \
            && grep -q "CONNECT .* déchiffrement : certificat refusé par le client" "$SORTIES/proxy-lab-$PORT_PROXY_DECHIFFRE.log"; then
            resultat T11 OK "proxy qui déchiffre le HTTPS : le miroir est joint, et le journal du proxy montre le certificat refusé par la cible"
        else
            resultat T11 KO "proxy qui déchiffre le HTTPS : miroir non joint, ou refus du certificat absent du journal du proxy (voir T11-https-dechiffre.txt)"
        fi
    fi

    # Un proxy écrit en https:// est refusé avant tout, avec la forme attendue.
    code=0
    lancer_bootstrap T11-proxy-en-https "" --proxy "https://127.0.0.1:$PORT_PROXY" --prenom "$PRENOM_TEST" || code=$?
    attendu_refus T11 T11-proxy-en-https 2 "Proxy refusé : attendu http://hote:port (http://, même pour du HTTPS)." "proxy écrit en https://" "$code"

    # Le même refus sur le réseau le plus lent à dire non : les noms se
    # résolvent, les connexions restent sans réponse. Mesuré avant la borne des
    # sondes (SONDE_MAX dans bootstrap.sh) : 383 secondes d'écran muet.
    t11_couper_sauf_les_noms
    if [[ -z $(cible "getent hosts $T11_MIROIR_HOTE" 2>/dev/null || true) ]]; then
        resultat T11 KO "sans proxy, noms résolus : cas non joué, la cible ne résout pas $T11_MIROIR_HOTE avec cette coupure"
    elif t11_isolee "sans proxy, noms résolus"; then
        code=0
        lancer_bootstrap T11-sans-proxy-noms-resolus "$depot" --prenom "$PRENOM_TEST" || code=$?
        remede=$(awk '/Miroir apt injoignable/ { getline; print; exit }' "$SORTIES/T11-sans-proxy-noms-resolus.txt" || true)
        if [[ $code == 1 && $remede == *"--proxy"* ]] && grep -qF "rien n'a été modifié" "$SORTIES/T11-sans-proxy-noms-resolus.txt" \
            && ((DUREE <= T11_REFUS_MAX_S)); then
            resultat T11 OK "sans proxy, noms résolus et connexions sans réponse : refus propre (code 1) en ${DUREE} s, pour $T11_REFUS_MAX_S s au plus, et le remède nomme --proxy"
        else
            resultat T11 KO "sans proxy, noms résolus et connexions sans réponse : code $code au lieu de 1, remède sans --proxy, ou refus en ${DUREE} s pour $T11_REFUS_MAX_S s au plus (voir T11-sans-proxy-noms-resolus.txt)"
        fi
    fi
    t11_couper

    if cible 'test ! -e /opt/decouverte && ! id stagiaire >/dev/null 2>&1 && ! command -v git >/dev/null 2>&1 && ! command -v ansible-playbook >/dev/null 2>&1 && test ! -e /etc/decouverte'; then
        resultat T11 OK "après ces refus, la cible est intacte (ni dépôt, ni compte, ni git, ni ansible)"
    else
        resultat T11 KO "la cible a été modifiée par un bootstrap refusé"
    fi
}

# --- T11 : les bootstraps complets --------------------------------------------------

# t11_bilan_vert <nom de sortie> <code de retour>
t11_bilan_vert() {
    [[ $2 == 0 ]] && grep -q "^BILAN : OK" "$SORTIES/$1.txt"
}

# Cible propre : l'arbre de travail, avec l'option --proxy.
t11_option_proxy() {
    local nom=T11-option-proxy libelle="option --proxy, arbre de travail, cible propre" code=0 repere
    titre "T11 : option --proxy (cible propre)"
    t11_isolee "$libelle" || return 1
    repere=$(proxy_repere "$PORT_PROXY")
    lancer_bootstrap "$nom" "" --proxy "$T11_MANDATAIRE" --prenom "$PRENOM_TEST" || code=$?
    proxy_extrait "$PORT_PROXY" "$repere" "$nom"
    if t11_bilan_vert "$nom" "$code" && grep -qF "Commit : ${COMMIT_TEST:0:7}" "$SORTIES/$nom.txt" \
        && grep -qxF "Proxy : $T11_MANDATAIRE (option --proxy)" "$SORTIES/$nom.txt"; then
        resultat T11 OK "$libelle : code de retour 0, bilan vert en ${DUREE} s, commit installé celui du cycle"
    else
        resultat T11 KO "$libelle : code de retour $code, ou commit installé qui n'est pas celui du cycle (voir $nom.txt)"
        return 1
    fi
    if ((T11_NB_MIROIR > 0 && T11_NB_PAQUETS > 0)); then
        resultat T11 OK "$libelle : apt est passé par le proxy ($T11_NB_MIROIR requêtes réussies vers $T11_MIROIR_HOTE, $T11_NB_PAQUETS paquets téléchargés)"
    else
        resultat T11 KO "$libelle : le journal du proxy ne montre pas le travail d'apt ($T11_NB_MIROIR requêtes vers $T11_MIROIR_HOTE, $T11_NB_PAQUETS paquet(s) ; voir $nom.proxy.log)"
    fi
    t11_apres "$libelle" "$nom-apres" "127[.]0[.]0[.]1:$PORT_PROXY"
}

# Second passage : le proxy n'est que dans l'environnement de root, dans une
# seule variable, en majuscules (wget et apt ne la lisent pas), et avec une
# barre finale. Le bootstrap doit le reprendre pour ses trois outils.
t11_environnement() {
    local nom=T11-environnement libelle="proxy dans l'environnement de root (HTTPS_PROXY seul), sans --proxy" code=0 repere
    titre "T11 : proxy pris dans l'environnement de root (second passage)"
    t11_isolee "$libelle" || return 1
    repere=$(proxy_repere "$PORT_PROXY")
    lancer_bootstrap "$nom" "HTTPS_PROXY=$T11_MANDATAIRE/" --prenom "$PRENOM_TEST" || code=$?
    proxy_extrait "$PORT_PROXY" "$repere" "$nom"
    if t11_bilan_vert "$nom" "$code" && ((T11_NB_MIROIR > 0)) \
        && grep -qxF "Proxy : $T11_MANDATAIRE/ (variable HTTPS_PROXY)" "$SORTIES/$nom.txt"; then
        resultat T11 OK "$libelle : repris pour wget, apt et git, bilan vert en ${DUREE} s, $T11_NB_MIROIR requêtes réussies vers $T11_MIROIR_HOTE par le proxy"
    else
        resultat T11 KO "$libelle : code de retour $code, $T11_NB_MIROIR requêtes réussies vers $T11_MIROIR_HOTE (voir $nom.txt)"
    fi
}

# Second passage : le chemin du jour J avec un proxy sans identifiant, option
# --proxy et dépôt public en https (la sonde et « git fetch » passent par
# CONNECT). C'est TP, derrière le proxy. Les paquets, eux, ont été téléchargés
# au premier passage. $1 : adresse du dépôt public, $2 : dernière étiquette publiée.
t11_depot_public() {
    local adresse="$1" etiquette="$2" nom=T11-depot-public libelle="dépôt public en https par l'option --proxy, second passage"
    local code=0 hote attendu installe repere nb_tunnels
    titre "T11 : dépôt public en https, à travers le proxy donné par --proxy (second passage)"
    t11_isolee "$libelle" || return 1
    hote="${adresse#*://}"
    hote="${hote%%/*}"
    attendu=$(commit_publie "$adresse" "$etiquette")
    repere=$(proxy_repere "$PORT_PROXY")
    lancer_bootstrap "$nom" "DECOUVERTE_REPO_URL=$adresse DECOUVERTE_REF=$etiquette" \
        --proxy "$T11_MANDATAIRE" --prenom "$PRENOM_TEST" || code=$?
    proxy_extrait "$PORT_PROXY" "$repere" "$nom"
    installe=$(commit_installe "$SORTIES/$nom.txt")
    nb_tunnels=$(journal_compter "$nom" 'CONNECT' "${hote//./[.]}" '200')
    if t11_bilan_vert "$nom" "$code" && [[ -n $installe && $attendu == "$installe"* ]] \
        && grep -qF "OK  Dépôt git joignable : $adresse" "$SORTIES/$nom.txt"; then
        resultat T11 OK "$libelle : sonde du dépôt réussie, étiquette $etiquette clonée, bilan vert en ${DUREE} s, commit installé $installe"
    else
        resultat T11 KO "$libelle : code $code, commit installé « $installe », attendu ${attendu:0:7} (voir $nom.txt)"
        return 1
    fi
    # Au moins deux tunnels : un pour la sonde (wget), un pour git.
    if ((nb_tunnels >= 2)); then
        resultat T11 OK "$libelle : $nb_tunnels tunnels CONNECT vers $hote:443 au journal du proxy (sonde, puis git)"
    else
        resultat T11 KO "$libelle : $nb_tunnels tunnel(s) CONNECT vers $hote:443 au journal du proxy (2 attendus au moins ; voir $nom.proxy.log)"
    fi
}

# Cible propre : le proxy exige un identifiant. La marche à suivre du
# dépannage : un shell root, le proxy exporté dans ce shell, puis la commande
# sans sudo. Toute l'installation passe donc par le proxy à identifiant. Le mot de passe ne passe donc par aucune ligne de commande. Le
# proxy annonce trois méthodes d'identification : git doit s'en tenir à Basic.
# Ici les commandes du shell root arrivent par son entrée standard : la frappe
# dans un terminal et l'historique du shell ne sont pas joués.
t11_shell_root() {
    local adresse="$1" etiquette="$2" nom=T11-shell-root libelle="proxy avec identifiant, exporté dans un shell root, cible propre"
    local code=0 debut hote repere nb_tunnels nb_407 motif lisible journal_bootstrap
    titre "T11 : proxy avec identifiant, dans l'environnement d'un shell root (cible propre)"
    t11_isolee "$libelle" || return 1
    hote="${adresse#*://}"
    hote="${hote%%/*}"
    repere=$(proxy_repere "$PORT_PROXY_STRICT")
    debut=$(date +%s)
    {
        printf 'export https_proxy=%q\n' "http://$PROXY_NOM:$PROXY_MOT_DE_PASSE@127.0.0.1:$PORT_PROXY_STRICT"
        printf 'wget -qO- %q | DECOUVERTE_REPO_URL=%q DECOUVERTE_REF=%q bash -s -- --prenom %q\n' \
            "$URL_BOOTSTRAP" "$adresse" "$etiquette" "$PRENOM_TEST"
    } | cible_tunnel_entree 'sudo -i' >"$SORTIES/$nom.txt" 2>&1 || code=$?
    DUREE=$(($(date +%s) - debut))
    proxy_extrait "$PORT_PROXY_STRICT" "$repere" "$nom"
    nb_tunnels=$(journal_compter "$nom" 'CONNECT' "${hote//./[.]}" '200')
    nb_407=$(journal_compter "$nom" 'CONNECT' "${hote//./[.]}" '407')
    if t11_bilan_vert "$nom" "$code" && ((T11_NB_MIROIR > 0 && T11_NB_PAQUETS > 0 && nb_tunnels >= 2)) \
        && grep -qxF "Proxy : http://127.0.0.1:$PORT_PROXY_STRICT (variable https_proxy, identifiant non affiché)" "$SORTIES/$nom.txt"; then
        resultat T11 OK "$libelle : bilan vert en ${DUREE} s, $T11_NB_MIROIR requêtes vers $T11_MIROIR_HOTE, $T11_NB_PAQUETS paquets et $nb_tunnels tunnels vers $hote acceptés par le proxy, qui annonce Negotiate, NTLM et Basic ($nb_407 refus 407 pour git)"
    else
        resultat T11 KO "$libelle : code de retour $code, $T11_NB_MIROIR requêtes vers $T11_MIROIR_HOTE, $T11_NB_PAQUETS paquet(s), $nb_tunnels tunnel(s) vers $hote (voir $nom.txt)"
        return 1
    fi

    # Le mot de passe ne doit traîner nulle part. Les recherches l'écrivent avec
    # une lettre entre crochets : elles ne se trouvent pas elles-mêmes dans le
    # journal de sudo.
    motif=$(t11_motif "$PROXY_MOT_DE_PASSE")
    lisible=$(t11_lisible_par_stagiaire "$motif")
    journal_bootstrap=$(cible "sudo grep -cE -e '$motif' /var/log/decouverte-bootstrap.log" || true)
    {
        echo
        echo "--- le mot de passe du proxy, là où le stagiaire peut lire"
        printf '%s\n' "$lisible"
        echo "--- le mot de passe du proxy dans /var/log/decouverte-bootstrap.log : ${journal_bootstrap:-?} ligne(s)"
    } >>"$SORTIES/$nom.txt"
    if [[ $lisible =~ ^"fichiers lus par le stagiaire : "[1-9][0-9]*" avec le témoin"$'\n'"journal du système lu par le stagiaire : "[1-9][0-9]*" ligne(s) avec le témoin, 0 avec le mot de passe du proxy"$ ]]; then
        resultat T11 OK "$libelle : le mot de passe n'est dans rien de ce que le stagiaire peut lire, ni fichier ni journal du système (où il retrouve pourtant le témoin passé exprès par une commande sudo)"
    else
        resultat T11 KO "$libelle : mot de passe lisible par le stagiaire, ou recherche sans valeur, témoin non retrouvé (voir $nom.txt)"
    fi
    if [[ $journal_bootstrap == 0 ]] && ! grep -qF -- "$PROXY_MOT_DE_PASSE" "$SORTIES/$nom.txt" \
        && [[ $(t11_traces "$motif" 2>&1 || true) == "$T11_SANS_TRACE" ]]; then
        resultat T11 OK "$libelle : le mot de passe n'est ni à l'écran, ni dans le journal du bootstrap, ni dans un fichier ou un processus de la machine"
    else
        resultat T11 KO "$libelle : mot de passe affiché, journalisé ou resté sur la machine (voir $nom.txt)"
    fi
    t11_apres "$libelle" "$nom-apres" "127[.]0[.]0[.]1:$PORT_PROXY_STRICT"
}

# Cible propre, réseau d'entreprise le plus défavorable : les noms se résolvent,
# les connexions directes restent sans réponse. La vraie mise à jour
# automatique du système, lancée ici comme elle l'est au démarrage, attend ce
# réseau en tenant le verrou dpkg, et ne s'arrête pas quand on le lui demande.
# Le bootstrap doit l'arrêter lui-même (rien n'est en cours d'installation) et
# aboutir par le proxy. Si elle ne garde pas le verrou sur cette base (rien à
# mettre à jour), le cas est sans objet et il est dit tel.
t11_verrou_reseau_muet() {
    local nom=T11-verrou-reseau-muet libelle="mise à jour automatique qui attend le réseau, verrou dpkg en main" code=0 detenteur
    titre "T11 : la mise à jour automatique attend un réseau muet, verrou dpkg en main (cible propre)"
    t11_isolee "$libelle" || return 1
    detenteur=$(
        cible_script <<'EOF' || true
sudo systemd-run --quiet --unit lab-maj-auto --collect /usr/bin/unattended-upgrade
sleep 45
sudo lslocks --noheadings --raw --output COMMAND,PATH | awk '$2 == "/var/lib/dpkg/lock-frontend" { print $1 }' | sort -u | paste -sd' '
EOF
    )
    if [[ $detenteur != unattended-upgr* ]]; then
        resultat T11 OK "$libelle : cas sans objet sur cette base, la mise à jour automatique n'a pas gardé le verrou 45 secondes (détenteur relevé : « ${detenteur:-aucun} »)"
        return 0
    fi
    lancer_bootstrap "$nom" "" --proxy "$T11_MANDATAIRE" --prenom "$PRENOM_TEST" || code=$?
    if t11_bilan_vert "$nom" "$code" && grep -qF "je l'arrête" "$SORTIES/$nom.txt" && ((DUREE < 240)); then
        resultat T11 OK "$libelle depuis 45 s : le bootstrap l'arrête (rien n'était en cours d'installation) et finit par un bilan vert en ${DUREE} s, par le proxy"
    else
        resultat T11 KO "$libelle : code de retour $code en ${DUREE} s, ou mise à jour non arrêtée (voir $nom.txt)"
    fi
}

# Arrêt du banc : Internet rétabli sur la cible, proxys arrêtés, et contrôle
# des proxys eux-mêmes. Une erreur du proxy ne doit pas passer pour une erreur
# du bootstrap, ni l'inverse.
t11_ranger() {
    local test="$1" port internes nombre
    retablir_internet >/dev/null 2>&1 || true
    for port in "${!PID_PROXY[@]}"; do
        proxy_au_repos "$port"
    done
    proxy_arreter
    internes=$(cat "$SORTIES"/proxy-lab-*.err 2>/dev/null | grep -c -E 'ERREUR INTERNE|JOURNAL INCOMPLET|Traceback' || true)
    nombre=$(cat "$SORTIES"/proxy-lab-*.log 2>/dev/null | wc -l || true)
    if [[ $PROXY_ARRET_PROPRE == oui ]] && ((internes == 0 && nombre > 0)); then
        resultat "$test" OK "les proxys de lab ont tenu tout le test : $nombre requêtes à leurs journaux, aucune erreur interne, arrêt propre"
    else
        resultat "$test" KO "les proxys de lab eux-mêmes sont en défaut ($internes erreur(s) interne(s), $nombre requêtes aux journaux, arrêt propre : $PROXY_ARRET_PROPRE) : les résultats de $test ne valent rien (voir proxy-lab-*.err)"
    fi
}

# --- T11 --------------------------------------------------------------------------

# Cible propre à l'appel (run-all.sh la remet à zéro juste avant).
t11_proxy() {
    local adresse hote etiquette
    titre "T11 : bootstrap derrière un proxy (sortie directe de la cible coupée)"
    T11_TEST=T11
    T11_NB_CAS=0
    T11_NB_PREUVES=0
    : >"$SORTIES/T11-coupure.txt"
    adresse=$(depot_public)
    etiquette=$(git ls-remote --tags --refs --sort=-v:refname "$adresse" 'v*' | sed -n '1s|.*refs/tags/||p' || true)
    if [[ -z $adresse || -z $etiquette ]]; then
        resultat T11 KO "dépôt public injoignable depuis la machine de dev, ou sans étiquette publiée (adresse « $adresse »)"
        return 0
    fi
    hote="${adresse#*://}"
    hote="${hote%%/*}"
    if ! proxy_demarrer "$hote"; then
        resultat T11 KO "les proxys de lab ne démarrent pas sur la machine de dev (voir proxy-lab-*.err)"
        proxy_arreter
        return 0
    fi
    t11_relever_miroir
    # Preuve de service, depuis la machine de dev : le proxy relaie vers le miroir de la cible.
    if ! http_proxy="$T11_MANDATAIRE" wget -q --spider --timeout=20 --tries=1 "$T11_SONDE"; then
        resultat T11 KO "le proxy de lab ne joint pas le miroir apt de la cible ($T11_SONDE) depuis la machine de dev"
        proxy_arreter
        return 0
    fi

    # Première cible propre : l'arbre de travail, puis le proxy de l'environnement.
    t11_couper
    if t11_option_proxy; then
        t11_environnement || true
    fi

    # Deuxième cible propre : les refus. Rien n'y est installé ensuite.
    remise_a_zero
    t11_couper
    t11_refus_attendus "$adresse"

    # Troisième cible propre : le proxy à identifiant, par un shell root, avec le
    # dépôt public en https ; puis le même dépôt par l'option --proxy.
    remise_a_zero
    t11_couper
    if t11_shell_root "$adresse" "$etiquette"; then
        t11_depot_public "$adresse" "$etiquette" || true
    fi

    # Quatrième cible propre : les noms se résolvent, les connexions directes
    # restent sans réponse, et la mise à jour automatique attend, verrou en main.
    remise_a_zero
    t11_couper_sauf_les_noms
    t11_verrou_reseau_muet || true

    if ((T11_NB_PREUVES == T11_NB_CAS)); then
        resultat T11 OK "coupure d'Internet prouvée avant chacun des $T11_NB_CAS cas (sonde directe du miroir en échec, la même réussie par le proxy)"
    fi
    t11_ranger T11
}

# --- T11P : après publication, les deux lignes du dépannage -------------------------

# Premier bloc de code de la section 3 de docs/depannage.md, tel quel.
t11_bloc_du_depannage() {
    awk '
        /^## 3[.] / { section = 1; next }
        /^## / { section = 0 }
        section && /^```/ { if (bloc) exit; bloc = 1; next }
        section && bloc { print }' "$RACINE/docs/depannage.md"
}

# La commande est lue dans le document : si le document change, le test suit.
# Elle se joue sur cible propre, sortie directe coupée, avec les adresses
# publiques : elle ne peut donc réussir qu'une fois la version publiée.
t11_proxy_publie() {
    local code=0 bloc commande reference adresse hote attendu installe complet debut secondes repere
    local motif_wget nb_script nb_depot nom=T11P-commande
    titre "T11P : les deux lignes du dépannage (section 3), adresses publiques, derrière le proxy"
    bloc=$(t11_bloc_du_depannage)
    motif_wget='^wget -qO- https://raw[.]githubusercontent[.]com/[^ ]+/bootstrap[.]sh [|] sudo bash -s -- --proxy http://PROXY:PORT --prenom [^ ]+$'
    if [[ $(wc -l <<<"$bloc") != 2 || $(sed -n 1p <<<"$bloc") != "export https_proxy=http://PROXY:PORT" ]] \
        || ! sed -n 2p <<<"$bloc" | grep -qE "$motif_wget"; then
        resultat T11P KO "docs/depannage.md, section 3 : bloc de commande introuvable (attendu en premier bloc de code, deux lignes : « export https_proxy=http://PROXY:PORT », puis la commande wget avec « --proxy http://PROXY:PORT »)"
        return 0
    fi
    reference=$(sed -n 's|.*raw\.githubusercontent\.com/[^/]*/[^/]*/\([^/]*\)/bootstrap\.sh.*|\1|p' <<<"$bloc")
    adresse=$(depot_public)
    attendu=$(commit_publie "$adresse" "$reference")
    if [[ -z $reference || -z $adresse || -z $attendu ]]; then
        resultat T11P KO "la référence « $reference » de la commande du dépannage n'est pas publiée sur « $adresse » : l'épreuve se joue après la publication"
        return 0
    fi
    commande="${bloc//PROXY:PORT/127.0.0.1:$PORT_PROXY}"
    hote="${adresse#*://}"
    hote="${hote%%/*}"

    remise_a_zero
    T11_TEST=T11P
    : >"$SORTIES/T11-coupure.txt"
    if ! proxy_demarrer "$hote"; then
        resultat T11P KO "les proxys de lab ne démarrent pas sur la machine de dev (voir proxy-lab-*.err)"
        proxy_arreter
        return 0
    fi
    t11_relever_miroir
    t11_couper
    if ! t11_isolee "commande du dépannage"; then
        t11_ranger T11P
        return 0
    fi
    resultat T11P OK "coupure d'Internet prouvée avant la commande (sonde directe du miroir en échec, la même réussie par le proxy)"

    printf 'Commande :\n%s\n' "$commande"
    repere=$(proxy_repere "$PORT_PROXY")
    debut=$(date +%s)
    # Telle que le tuteur la tape : ni variable de test, ni « pipefail ».
    cible_tunnel "$commande" >"$SORTIES/$nom.txt" 2>&1 || code=$?
    secondes=$(($(date +%s) - debut))
    proxy_extrait "$PORT_PROXY" "$repere" "$nom"
    installe=$(commit_installe "$SORTIES/$nom.txt")
    complet=$(cible 'sudo git -C /opt/decouverte rev-parse HEAD' 2>/dev/null || true)
    nb_script=$(journal_compter "$nom" 'CONNECT' 'raw[.]githubusercontent[.]com' '200')
    nb_depot=$(journal_compter "$nom" 'CONNECT' "${hote//./[.]}" '200')

    if t11_bilan_vert "$nom" "$code" && [[ -n $installe && $attendu == "$installe"* && $complet == "$attendu" ]]; then
        resultat T11P OK "commande du dépannage (référence $reference) sur cible propre, derrière le proxy : bilan vert en $secondes s, commit installé $installe, celui de la référence publiée"
    else
        resultat T11P KO "commande du dépannage (référence $reference) derrière le proxy : code $code, commit installé « $installe », attendu ${attendu:0:7} (voir $nom.txt)"
        t11_ranger T11P
        return 0
    fi
    if ((nb_script >= 1 && nb_depot >= 2 && T11_NB_MIROIR > 0 && T11_NB_PAQUETS > 0)); then
        resultat T11P OK "tout est passé par le proxy : $nb_script tunnel(s) vers raw.githubusercontent.com (le script), $nb_depot vers $hote (sonde et git), $T11_NB_MIROIR requêtes vers $T11_MIROIR_HOTE, $T11_NB_PAQUETS paquets"
    else
        resultat T11P KO "le journal du proxy est incomplet : $nb_script tunnel(s) vers raw.githubusercontent.com, $nb_depot vers $hote, $T11_NB_MIROIR requêtes vers $T11_MIROIR_HOTE, $T11_NB_PAQUETS paquet(s) (voir $nom.proxy.log)"
    fi
    t11_ranger T11P
}
