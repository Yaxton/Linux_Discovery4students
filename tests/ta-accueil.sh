# TA : accueil du terminal, mémo, gadgets, et paquet optionnel en échec (B7).
# Ces contrôles ne sont pas numérotés dans la spec. Fichier sourcé par run-all.sh.
# shellcheck shell=bash

ta_accueil() {
    local sortie="$SORTIES/TA-terminal.txt" code=0 mot nb_ko=0 lignes
    titre "TA : accueil du terminal, mémo et gadgets"
    cible "mkdir -p $DOSSIER_TESTS && chmod 0755 $DOSSIER_TESTS"
    scp -q "$RACINE/tests/pilote-pty.py" "$RACINE/tests/accueil/terminal.scenario" \
        "$RACINE/tests/accueil/fichiers-du-stagiaire.sh" "$CIBLE:$DOSSIER_TESTS/"
    cible "chmod -R a+rX $DOSSIER_TESTS"
    en_stagiaire "python3 $DOSSIER_TESTS/pilote-pty.py /home/stagiaire $DOSSIER_TESTS/terminal.scenario -- bash" \
        >"$sortie" 2>&1 || code=$?

    for mot in "Bonjour $PRENOM_TEST" "Tab" "Flèche haut" "Ctrl+C" "aide" "gameshell" "mission"; do
        if ! sed -n '1,/taper : aide/p' "$sortie" | grep -qF -- "$mot"; then
            echo "absent de l'accueil : $mot" >>"$sortie"
            nb_ko=$((nb_ko + 1))
        fi
    done
    # Après la ligne de bienvenue : cinq lignes au plus (section 7.1).
    lignes=$(awk '/Bonjour/ && !vu { vu = 1; next } vu && /taper : aide/ { exit } vu' "$sortie" | grep -vE '\$ *$' | grep -c . || true)
    if ((code == 0 && nb_ko == 0 && lignes <= 5)); then
        resultat TA OK "à l'ouverture d'un terminal : bannière au prénom, puis $lignes lignes (Tab, flèche haut, Ctrl+C, aide, gameshell, mission)"
    else
        resultat TA KO "message d'accueil du terminal : $nb_ko élément(s) absent(s), $lignes lignes, code $code (voir TA-terminal.txt)"
    fi

    if grep -qF "MÉMO DES COMMANDES LINUX" "$sortie" && grep -qF "AltGr + 6" "$sortie" && grep -qF "cowsay Bonjour" "$sortie"; then
        resultat TA OK "aide affiche le mémo, les touches AZERTY et les gadgets avec un exemple"
    else
        resultat TA KO "aide n'affiche pas tout le mémo (voir TA-terminal.txt)"
    fi

    {
        en_stagiaire "bash $DOSSIER_TESTS/fichiers-du-stagiaire.sh"
        echo "paquets optionnels absents : $(cible 'cat /var/lib/decouverte/paquets-optionnels-absents' | tr '\n' ' ')"
    } >"$SORTIES/TA-fichiers.txt" 2>&1 || true
    if [[ $(grep -c '^OK' "$SORTIES/TA-fichiers.txt") -eq 11 ]] && ! grep -q '^ABSENT' "$SORTIES/TA-fichiers.txt"; then
        resultat TA OK "mémo et LISEZ-MOI chez le stagiaire, les 9 commandes de la liste des gadgets sont installées"
    else
        resultat TA KO "mémo, LISEZ-MOI ou gadgets : voir TA-fichiers.txt"
    fi
}

# B7 : un paquet optionnel introuvable ne doit pas arrêter le bootstrap, et doit
# apparaître dans le bilan.
ta_optionnel_absent() {
    local code=0
    titre "TA : un paquet optionnel introuvable n'arrête pas le bootstrap (B7)"
    cible 'printf "{\"decouverte_paquets_optionnels_en_plus\": [\"decouverte-paquet-inexistant\"]}\n" | sudo tee /root/vars-test.json >/dev/null'
    lancer_bootstrap TA-optionnel-absent "DECOUVERTE_ANSIBLE_VARS=/root/vars-test.json" --prenom "$PRENOM_TEST" || code=$?
    cible 'sudo rm -f /root/vars-test.json'
    if ((code == 0)) && grep -q "^BILAN : OK" "$SORTIES/TA-optionnel-absent.txt" \
        && grep -q "paquets optionnels non installés : .*decouverte-paquet-inexistant" "$SORTIES/TA-optionnel-absent.txt"; then
        resultat TA OK "paquet optionnel introuvable : bilan vert, code 0, et le paquet manquant est nommé dans le bilan"
    else
        resultat TA KO "paquet optionnel introuvable : code $code (voir TA-optionnel-absent.txt)"
    fi
}

# Un prénom composé, avec accent, tiret, espace et apostrophe, doit traverser
# toute la chaîne : options du bootstrap, Ansible, accueil du terminal.
ta_prenom_compose() {
    local code=0 prenom="Zoé-Lou d'Arc" sortie="$SORTIES/TA-terminal-prenom-compose.txt"
    titre "TA : prénom composé, accentué, avec espace et apostrophe"
    lancer_bootstrap TA-prenom-compose "" --prenom "$prenom" || code=$?
    en_stagiaire "python3 $DOSSIER_TESTS/pilote-pty.py /home/stagiaire $DOSSIER_TESTS/terminal.scenario -- bash" >"$sortie" 2>&1 || true
    if ((code == 0)) && grep -q "^BILAN : OK" "$SORTIES/TA-prenom-compose.txt" && grep -qF "Bonjour $prenom !" "$sortie"; then
        resultat TA OK "prénom « $prenom » : bilan vert, et l'accueil du terminal l'affiche tel quel"
    else
        resultat TA KO "prénom « $prenom » : code $code (voir TA-prenom-compose.txt et TA-terminal-prenom-compose.txt)"
    fi
    # Retour au prénom de test pour la suite du cycle.
    code=0
    lancer_bootstrap TA-prenom-retour "" --prenom "$PRENOM_TEST" || code=$?
    if ((code != 0)); then
        resultat TA KO "retour au prénom de test : code $code (voir TA-prenom-retour.txt)"
    fi
}
