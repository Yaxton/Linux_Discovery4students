# T9 : contrôles préalables du bootstrap. Fichier sourcé par run-all.sh.
# shellcheck shell=bash

# attendu_refus <test> <nom de sortie> <code attendu> <texte attendu> <libellé>
attendu_refus() {
    local test="$1" nom="$2" code_attendu="$3" texte="$4" libelle="$5" code="$6"
    if [[ $code == "$code_attendu" ]] && grep -qF -- "$texte" "$SORTIES/$nom.txt"; then
        resultat "$test" OK "$libelle : refus propre (code $code, message « $texte »)"
    else
        resultat "$test" KO "$libelle : code $code au lieu de $code_attendu, ou message « $texte » absent (voir $nom.txt)"
    fi
}

# Sur cible propre : chaque cas doit être refusé avant toute modification.
t9_prealables() {
    local code
    titre "T9 : contrôles préalables (cible propre, rien ne doit être modifié)"

    cible 'printf "ID=debian\nVERSION_ID=\"12\"\nVERSION_CODENAME=bookworm\n" >/tmp/os-release-test'
    code=0
    lancer_bootstrap T9-mauvais-os "DECOUVERTE_TEST_OS_RELEASE=/tmp/os-release-test" --prenom "$PRENOM_TEST" || code=$?
    attendu_refus T9 T9-mauvais-os 1 "Système non prévu" "mauvais OS simulé" "$code"
    cible 'rm -f /tmp/os-release-test'

    code=0
    lancer_bootstrap T9-disque "DECOUVERTE_TEST_ESPACE_LIBRE_MO=1024" --prenom "$PRENOM_TEST" || code=$?
    attendu_refus T9 T9-disque 1 "Espace disque libre insuffisant" "disque insuffisant simulé" "$code"

    couper_internet
    code=0
    lancer_bootstrap T9-sans-reseau "" --prenom "$PRENOM_TEST" || code=$?
    retablir_internet
    attendu_refus T9 T9-sans-reseau 1 "Miroir apt injoignable" "ni réseau ni bundle" "$code"

    code=0
    cible_tunnel "set -o pipefail; wget -qO- $URL_BOOTSTRAP | bash -s -- --prenom $PRENOM_TEST" \
        >"$SORTIES/T9-sans-root.txt" 2>&1 || code=$?
    attendu_refus T9 T9-sans-root 2 "doit être lancé en root" "lancement sans sudo" "$code"

    # Téléchargement coupé : au milieu du fichier, puis à plusieurs endroits de la
    # dernière ligne. Rien ne doit s'exécuter : aucune étape ne doit s'afficher.
    local taille coupe nb_executes=0
    taille=$(wc -c <"$SERVEUR_DIR/bootstrap.sh")
    : >"$SORTIES/T9-tronque.txt"
    for coupe in 6000 $((taille - 30)) $((taille - 20)) $((taille - 12)) $((taille - 6)) $((taille - 2)); do
        echo "--- coupure à l'octet $coupe sur $taille" >>"$SORTIES/T9-tronque.txt"
        cible_tunnel "wget -qO- $URL_BOOTSTRAP | head -c $coupe | sudo bash -s -- --prenom $PRENOM_TEST" \
            >>"$SORTIES/T9-tronque.txt" 2>&1 || true
    done
    nb_executes=$(grep -c '^\[1/' "$SORTIES/T9-tronque.txt" || true)
    if ((nb_executes == 0)); then
        resultat T9 OK "téléchargement tronqué (6 coupures, dont 5 dans la dernière ligne) : rien n'est exécuté"
    else
        resultat T9 KO "téléchargement tronqué : le script a commencé à s'exécuter $nb_executes fois (voir T9-tronque.txt)"
    fi

    code=0
    lancer_bootstrap T9-option "" --option-inconnue || code=$?
    attendu_refus T9 T9-option 2 "Option inconnue" "option inconnue" "$code"

    if cible 'test ! -e /opt/decouverte && ! id stagiaire >/dev/null 2>&1 && ! command -v git >/dev/null 2>&1 && ! command -v ansible-playbook >/dev/null 2>&1 && test ! -e /etc/decouverte'; then
        resultat T9 OK "après ces refus, la cible est intacte (ni dépôt, ni compte, ni git, ni ansible)"
    else
        resultat T9 KO "la cible a été modifiée par un bootstrap refusé"
    fi
}

# Sur cible propre : le verrou dpkg est tenu au lancement par une installation
# en cours (un processus nommé dpkg) : le bootstrap doit attendre, sans
# l'interrompre, puis réussir sans intervention.
t9_verrou() {
    local code=0 montage
    titre "T9 : verrou dpkg tenu pendant le lancement"
    montage=$(
        cible_script <<'EOF' || true
cat >/tmp/lab-verrou.py <<'PYTHON'
import fcntl
import time

verrous = []
for chemin in ("/var/lib/dpkg/lock-frontend", "/var/lib/dpkg/lock"):
    fichier = open(chemin, "a")
    fcntl.lockf(fichier, fcntl.LOCK_EX)
    verrous.append(fichier)
time.sleep(75)
PYTHON
# Le même python3 sous le nom « dpkg » : pour le bootstrap, un paquet s'installe.
# Le lien est à root, hors de /tmp, où root ne suit pas le lien d'un autre compte.
sudo install -d -m 0755 /run/lab-verrou
sudo ln -sf "$(command -v python3)" /run/lab-verrou/dpkg
sudo systemd-run --quiet --unit lab-verrou --collect /run/lab-verrou/dpkg /tmp/lab-verrou.py
sleep 2
if [ "$(systemctl is-active lab-verrou)" = active ] && pgrep -x dpkg >/dev/null; then
    echo "verrou tenu par un processus nommé dpkg"
fi
EOF
    )
    if [[ $montage != *"verrou tenu par un processus nommé dpkg"* ]]; then
        resultat T9 KO "verrou dpkg tenu au lancement : le montage du test n'a pas pris le verrou"
        return 0
    fi
    lancer_bootstrap T9-verrou "" --prenom "$PRENOM_TEST" || code=$?
    if ((code == 0)) && grep -q "Verrou dpkg occupé" "$SORTIES/T9-verrou.txt" && grep -q "^BILAN : OK" "$SORTIES/T9-verrou.txt" \
        && ! grep -q "je l'arrête" "$SORTIES/T9-verrou.txt" && ((DUREE >= 75)); then
        resultat T9 OK "verrou dpkg tenu 75 s au lancement par une installation en cours : attente annoncée, rien n'est interrompu, puis bilan vert (${DUREE} s)"
    else
        resultat T9 KO "verrou dpkg tenu au lancement : code $code (voir T9-verrou.txt)"
    fi
}

# Second passage : le verrou est tenu par un processus qui n'installe rien et
# qui ne s'arrête pas quand on le lui demande. C'est ce que fait la mise à jour
# automatique quand elle attend un réseau qui ne répond pas. Le bootstrap doit
# l'arrêter lui-même, vite, et aboutir.
t9_verrou_sans_installation() {
    local code=0 etat montage
    titre "T9 : verrou dpkg tenu par un processus qui n'installe rien et ignore l'arrêt demandé"
    montage=$(
        cible_script <<'EOF' || true
cat >/tmp/lab-attente.py <<'PYTHON'
import fcntl
import signal
import time

signal.signal(signal.SIGTERM, lambda numero, cadre: None)
verrous = []
for chemin in ("/var/lib/dpkg/lock-frontend", "/var/lib/dpkg/lock"):
    fichier = open(chemin, "a")
    fcntl.lockf(fichier, fcntl.LOCK_EX)
    verrous.append(fichier)
time.sleep(900)
PYTHON
sudo systemd-run --quiet --unit lab-attente --collect python3 /tmp/lab-attente.py
sleep 2
if [ "$(systemctl is-active lab-attente)" = active ] && ! pgrep -x dpkg >/dev/null; then
    echo "verrou tenu, aucun dpkg en cours"
fi
EOF
    )
    if [[ $montage != *"verrou tenu, aucun dpkg en cours"* ]]; then
        resultat T9 KO "verrou tenu sans installation en cours : le montage du test n'a pas pris le verrou"
        return 0
    fi
    lancer_bootstrap T9-verrou-sans-installation "" --prenom "$PRENOM_TEST" || code=$?
    etat=$(cible 'systemctl is-active lab-attente 2>&1 || true')
    if ((code == 0 && DUREE < 120)) && grep -qF "je l'arrête" "$SORTIES/T9-verrou-sans-installation.txt" \
        && grep -q "^BILAN : OK" "$SORTIES/T9-verrou-sans-installation.txt" && [[ $etat != active ]]; then
        resultat T9 OK "verrou dpkg tenu par un processus qui n'installe rien et ignore l'arrêt demandé : le bootstrap l'arrête et finit par un bilan vert (${DUREE} s)"
    else
        resultat T9 KO "verrou tenu sans installation en cours : code $code en ${DUREE} s, processus « $etat » (voir T9-verrou-sans-installation.txt)"
    fi
}

# Sur cible propre : horloge reculée de six mois. Le bootstrap doit refuser, et
# la correction qu'il annonce doit suffire pour qu'il réussisse ensuite.
t9_horloge() {
    local code=0 code_correction=0 ecart=999999 essai=0 correction="sudo systemctl restart chrony"
    titre "T9 : horloge fausse, refus puis correction annoncée"
    cible 'sudo date -s "2026-06-01 09:00:00" >/dev/null && date "+horloge de la cible faussée : %F %T"' || true
    lancer_bootstrap T9-horloge "" --prenom "$PRENOM_TEST" || code=$?
    attendu_refus T9 T9-horloge 1 "Horloge système fausse" "horloge reculée de six mois" "$code"

    if ! grep -qF -- "$correction" "$SORTIES/T9-horloge.txt"; then
        resultat T9 KO "horloge fausse : la correction « $correction » n'est pas annoncée (voir T9-horloge.txt)"
    else
        # Un échec de la correction doit donner un KO, pas arrêter le cycle.
        cible "$correction" || code_correction=$?
        local heure_cible
        for essai in $(seq 30); do
            heure_cible=$(cible 'date +%s' || true)
            if [[ $heure_cible =~ ^[0-9]+$ ]]; then
                ecart=$((heure_cible - $(date +%s)))
                if ((ecart > -120 && ecart < 120)); then
                    break
                fi
            fi
            sleep 2
        done
        if ((code_correction == 0 && ecart > -120 && ecart < 120)); then
            resultat T9 OK "horloge fausse : « $correction » remet la cible à l'heure (essai $essai sur 30, écart $ecart s)"
        else
            resultat T9 KO "horloge fausse : « $correction » ne remet pas la cible à l'heure (code $code_correction, écart $ecart s)"
        fi
    fi
    # Quoi qu'il arrive, la suite se joue avec une horloge juste.
    if ((ecart <= -120 || ecart >= 120)); then
        cible "sudo date -s @$(date +%s) >/dev/null" || true
    fi

    code=0
    lancer_bootstrap T9-horloge-apres "" --prenom "$PRENOM_TEST" || code=$?
    if ((code == 0)) && grep -q "^BILAN : OK" "$SORTIES/T9-horloge-apres.txt"; then
        resultat T9 OK "horloge corrigée : le bootstrap relancé donne un bilan vert (${DUREE} s)"
    else
        resultat T9 KO "horloge corrigée : bootstrap relancé en échec, code $code (voir T9-horloge-apres.txt)"
    fi
}
