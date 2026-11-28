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
        # L'accueil est ce qui précède la ligne du pilote, sans elle : elle contient « aide ».
        if ! sed '/^\[pilote\] taper : aide/,$d' "$sortie" | grep -qF -- "$mot"; then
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

# B3 : un clavier qui n'est pas en « fr » donne un avertissement, pas un échec.
# La correction annoncée doit régler le fichier système et le serveur graphique.
ta_clavier() {
    local code=0 sortie="$SORTIES/TA-clavier.txt" correction="sudo decouverte-admin clavier"
    titre "TA : clavier en QWERTY, avertissement puis correction annoncée"
    cible_script <<'EOF' || true
sudo sed -i -e 's/^XKBLAYOUT=.*/XKBLAYOUT="us"/' -e 's/^XKBVARIANT=.*/XKBVARIANT=""/' /etc/default/keyboard
sudo udevadm trigger --subsystem-match=input --action=change
sudo udevadm settle --timeout=10
EOF
    lancer_bootstrap TA-clavier-bootstrap "" --prenom "$PRENOM_TEST" || code=$?
    if ((code == 0)) && grep -q "^BILAN : OK" "$SORTIES/TA-clavier-bootstrap.txt" \
        && [[ $(grep -c "Clavier : disposition 'us' au lieu de 'fr'" "$SORTIES/TA-clavier-bootstrap.txt") -eq 2 ]] \
        && [[ $(grep -cF -- "$correction" "$SORTIES/TA-clavier-bootstrap.txt") -eq 2 ]]; then
        resultat TA OK "clavier « us » : avertissement et correction affichés au contrôle puis rappelés dans le bilan, qui reste vert"
    else
        resultat TA KO "clavier « us » : avertissement, rappel ou bilan vert absent, code $code (voir TA-clavier-bootstrap.txt)"
    fi

    # Dans un vrai terminal, sous le compte du tuteur : la commande règle le
    # clavier, puis lui fait choisir de nouveau son mot de passe.
    local outils='disposition_ecran() { sudo env DISPLAY=:0 XAUTHORITY=/var/run/lightdm/root/:0 setxkbmap -query | sed -n "s/^layout: *//p"; }'
    scp -q "$RACINE/tests/accueil/clavier.scenario" "$CIBLE:$DOSSIER_TESTS/"
    {
        # shellcheck disable=SC2016
        cible "$outils"'; echo "écran avant correction : $(disposition_ecran)"'
        # shellcheck disable=SC2016
        cible "python3 $DOSSIER_TESTS/pilote-pty.py \"\$HOME\" $DOSSIER_TESTS/clavier.scenario -- bash" || echo "pilote : code $?"
        # La sortie du pilote s'arrête sur une invite, sans retour à la ligne.
        echo
        # shellcheck disable=SC2016
        cible "$outils"'; sleep 2; echo "fichier après correction : $(grep -E "^XKB(LAYOUT|VARIANT)=" /etc/default/keyboard | paste -sd" ")"; echo "écran après correction : $(disposition_ecran)"'
    } >"$sortie" 2>&1 || true
    if grep -qx "écran avant correction : us" "$sortie" \
        && grep -qx 'fichier après correction : XKBLAYOUT="fr" XKBVARIANT=""' "$sortie" \
        && grep -qx "écran après correction : fr" "$sortie"; then
        resultat TA OK "« $correction » : le fichier système et l'écran de connexion passent de « us » à « fr » sans redémarrage"
    else
        resultat TA KO "« $correction » ne remet pas le clavier en français (voir TA-clavier.txt)"
    fi
    if grep -qF "Choisis-le de nouveau maintenant" "$sortie" && ! grep -q "MOTIF NON VU\|^pilote : code" "$sortie" \
        && grep -qE "mis à jour avec succès|updated successfully" "$sortie"; then
        resultat TA OK "« $correction » dans un terminal : elle fait choisir de nouveau le mot de passe du tuteur, et le changement réussit"
    else
        resultat TA KO "« $correction » ne fait pas choisir de nouveau le mot de passe (voir TA-clavier.txt)"
    fi

    # Sans terminal (pas de saisie possible), elle donne la commande à taper.
    cible_script >"$SORTIES/TA-clavier-sans-terminal.txt" 2>&1 <<EOF || true
sudo sed -i -e 's/^XKBLAYOUT=.*/XKBLAYOUT="us"/' /etc/default/keyboard
$correction </dev/null
$correction </dev/null
EOF
    if [[ $(grep -c "Tape tout de suite : sudo passwd " "$SORTIES/TA-clavier-sans-terminal.txt") -eq 1 ]] \
        && [[ $(grep -c "^OK  Clavier réglé en français" "$SORTIES/TA-clavier-sans-terminal.txt") -eq 2 ]]; then
        resultat TA OK "« $correction » sans terminal : elle donne la commande du mot de passe, et ne redemande rien quand le clavier est déjà en français"
    else
        resultat TA KO "« $correction » sans terminal (voir TA-clavier-sans-terminal.txt)"
    fi
}
