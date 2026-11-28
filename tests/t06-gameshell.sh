# T6 : GameShell. Fichier sourcé par run-all.sh.
# shellcheck shell=bash

GAMESHELL_VERSION=v0.6.0
GAMESHELL_COMMIT=285d8b1a9d5078ef1da4ebf7e509b4db668479cd
GAMESHELL_SOURCES=https://github.com/phyver/GameShell.git
DOSSIER_TESTS=/tmp/decouverte-tests

# Dépose sur la cible le pilote de pseudo-terminal et les scénarios.
deposer_pilote() {
    cible "rm -rf $DOSSIER_TESTS && mkdir -p $DOSSIER_TESTS && chmod 0755 $DOSSIER_TESTS"
    scp -q "$RACINE/tests/pilote-pty.py" "$RACINE"/tests/gameshell/*.scenario "$CIBLE:$DOSSIER_TESTS/"
    cible "chmod -R a+rX $DOSSIER_TESTS"
}

# jouer_scenario <scénario> <nom de sortie> [lignes] [colonnes] : lance « gameshell »
# dans une session du stagiaire. Par défaut le terminal est très haut : GameShell
# affiche alors ses énoncés d'un seul tenant, sans s'arrêter page par page.
jouer_scenario() {
    en_stagiaire "PILOTE_LIGNES=${3:-200} PILOTE_COLONNES=${4:-160} python3 $DOSSIER_TESTS/pilote-pty.py /home/stagiaire $DOSSIER_TESTS/$1.scenario -- gameshell" \
        >"$SORTIES/$2.txt" 2>&1
}

# attendu <test> <fichier> <texte> <libellé>
attendu() {
    if grep -qF -- "$3" "$SORTIES/$2.txt"; then
        resultat "$1" OK "$4"
    else
        resultat "$1" KO "$4 : texte « $3 » absent (voir $2.txt)"
    fi
}

# Le contrôle visuel de docs/jour-J.md : le tuteur lance le jeu sous son propre
# compte, dans une fenêtre ordinaire, avec la suite de touches du document. Le
# dossier du stagiaire ne doit pas en être changé.
t6_controle_du_tuteur() {
    local code=0 avant apres
    avant=$(cible 'sudo ls -la --time-style=+%s /home/stagiaire/gameshell | sha256sum')
    # shellcheck disable=SC2016
    cible 'rm -rf "$HOME/gameshell"'
    # shellcheck disable=SC2016
    cible "PILOTE_LIGNES=24 PILOTE_COLONNES=80 python3 $DOSSIER_TESTS/pilote-pty.py \"\$HOME\" $DOSSIER_TESTS/premier-lancement.scenario -- gameshell" \
        >"$SORTIES/T6-controle-du-tuteur.txt" 2>&1 || code=$?
    apres=$(cible 'sudo ls -la --time-style=+%s /home/stagiaire/gameshell | sha256sum')
    if ((code == 0)) && grep -qF "Bienvenue dans GameShell" "$SORTIES/T6-controle-du-tuteur.txt" && [[ -n $avant && $avant == "$apres" ]]; then
        resultat T6 OK "contrôle du tuteur, sous son compte, fenêtre de 24 lignes : Entrée, barre d'espace, Entrée, gsh exit ; le dossier du stagiaire n'est pas touché"
    else
        resultat T6 KO "contrôle du tuteur dans une fenêtre de 24 lignes : code $code, ou dossier du stagiaire modifié (voir T6-controle-du-tuteur.txt)"
    fi
}

t6_gameshell() {
    local code=0
    titre "T6 : GameShell (français, mission 1, sortie, reprise)"
    deposer_pilote

    jouer_scenario partie T6-partie || code=$?
    if ((code == 0)); then
        resultat T6 OK "première partie jouée sans blocage par la commande gameshell"
    else
        resultat T6 KO "première partie : une invite attendue n'est pas venue (voir T6-partie.txt)"
    fi
    attendu T6 T6-partie "Bienvenue dans GameShell" "le jeu démarre en français"
    attendu T6 T6-partie "Allez tout en haut du donjon" "la première mission s'affiche"
    attendu T6 T6-partie "vous avez réussi la mission 1" "la mission 1 est validée"

    if cible 'sudo test -s /home/stagiaire/gameshell/gameshell-save.sh && sudo test ! -e /home/stagiaire/gameshell/gameshell'; then
        resultat T6 OK "à la sortie, la sauvegarde existe et le dossier de travail du jeu est retiré"
    else
        resultat T6 KO "à la sortie : sauvegarde absente ou dossier de travail resté"
    fi

    code=0
    jouer_scenario reprise T6-reprise || code=$?
    if ((code == 0)) && grep -qF "Reprise de ta partie" "$SORTIES/T6-reprise.txt"; then
        resultat T6 OK "la commande gameshell reprend la sauvegarde, sur la mission 2"
    else
        resultat T6 KO "reprise de la sauvegarde (voir T6-reprise.txt)"
    fi
    attendu T6 T6-reprise "Allez dans la cave" "la mission 2 s'affiche après reprise"
    attendu T6 T6-reprise "Quitte d'abord le jeu en tapant :   gsh exit" "tapée dans GameShell, la commande mission demande de quitter le jeu d'abord"

    t6_controle_du_tuteur

    # Dans la fenêtre par défaut du terminal (24 lignes de 80 colonnes), l'énoncé
    # est plus long que l'écran : GameShell l'affiche page par page.
    code=0
    jouer_scenario fenetre-par-defaut T6-fenetre-par-defaut 24 80 || code=$?
    if ((code == 0)) && grep -qF "barre d'espace" "$SORTIES/T6-fenetre-par-defaut.txt"; then
        resultat T6 OK "dans une fenêtre de 24 lignes, l'énoncé s'affiche page par page et la touche q rend la main"
    else
        resultat T6 KO "dans une fenêtre de 24 lignes (voir T6-fenetre-par-defaut.txt)"
    fi

    # Coupure brutale, puis relance : pas de question, pas de dossier qui s'accumule.
    jouer_scenario coupure T6-coupure || true
    cible 'sudo pkill -KILL -u stagiaire; sleep 1; sudo ls -A /home/stagiaire/gameshell' >"$SORTIES/T6-apres-coupure.txt" 2>&1 || true
    code=0
    jouer_scenario reprise T6-apres-coupure-reprise || code=$?
    if ((code == 0)) && ! cible 'sudo ls -A /home/stagiaire/gameshell' | grep -qE '^gameshell(\.[0-9]+)?$'; then
        resultat T6 OK "après une coupure brutale, le jeu repart sur la mission 2 et ne laisse aucun dossier de travail"
    else
        resultat T6 KO "après une coupure brutale (voir T6-apres-coupure-reprise.txt)"
    fi
}

# Récupère les sources de GameShell à la version embarquée (elles contiennent la
# solution automatique de chaque mission, absente de l'archive publiée).
sources_gameshell() {
    local cache="$RACINE/dist/cache/GameShell-$GAMESHELL_VERSION"
    if [[ ! -d $cache/.git ]]; then
        mkdir -p "$RACINE/dist/cache"
        git clone -q --depth 1 --branch "$GAMESHELL_VERSION" "$GAMESHELL_SOURCES" "$cache" 2>/dev/null
    fi
    [[ $(git -C "$cache" rev-parse HEAD) == "$GAMESHELL_COMMIT" ]] || return 1
    printf '%s\n' "$cache"
}

# Toutes les missions, résolues par la suite de vérification du projet amont,
# sur la cible et en tant que stagiaire. Installe un affichage virtuel (xvfb)
# sur la cible : à lancer en fin de cycle, avant une remise à zéro.
t6_gameshell_etendu() {
    local sources sortie="$SORTIES/T6-toutes-missions.txt" archive
    titre "T6 étendu : les 44 missions de GameShell avec leur solution automatique"
    if ! sources=$(sources_gameshell); then
        resultat T6 KO "sources de GameShell $GAMESHELL_VERSION introuvables ou commit inattendu"
        return 0
    fi
    archive="$SORTIES/gameshell-sources.tgz"
    tar -czf "$archive" --exclude=.git -C "$(dirname "$sources")" "$(basename "$sources")"
    cible "mkdir -p $DOSSIER_TESTS && chmod 0755 $DOSSIER_TESTS"
    scp -q "$archive" "$CIBLE:$DOSSIER_TESTS/gameshell-sources.tgz"
    rm -f "$archive"
    cible_script >"$sortie" 2>&1 <<EOF || true
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y -q --no-install-recommends xvfb xauth >/dev/null 2>&1
sudo rm -rf /tmp/gameshell-verification
sudo install -d -o stagiaire -g stagiaire /tmp/gameshell-verification
sudo -u stagiaire -H bash -c '
    cd /tmp/gameshell-verification &&
    tar -xzf $DOSSIER_TESTS/gameshell-sources.tgz &&
    cd GameShell-$GAMESHELL_VERSION &&
    export LANG=fr_FR.UTF-8 LANGUAGE=fr &&
    ./utils/archive.sh -at -N verification >/dev/null 2>&1 &&
    timeout 900 xvfb-run -a ./verification.sh -q -c "gsh systemconfig; for _ in \\\$(seq 50); do gsh auto --abort < <(echo gsh); done; gsh stat" </dev/null 2>&1
' | grep -E "missions? réussies|missions? annulée|a échoué|^GNU bash|^mawk" | cut -c1-300
EOF
    if grep -qE '^44 missions réussies' "$sortie"; then
        resultat T6 OK "les 44 missions de GameShell $GAMESHELL_VERSION sont résolues par leur solution automatique sur la cible"
    else
        resultat T6 KO "toutes les missions de GameShell ne passent pas sur la cible (voir T6-toutes-missions.txt)"
    fi
}
