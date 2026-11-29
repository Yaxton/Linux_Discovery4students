# T7 : deuxième partie de la journée (SPEC, 7.4 et 7.5). Promotion, serveur web
# démarré par le stagiaire avec les seules commandes de sa fiche, page modifiée,
# journal d'accès, incidents et leurs tickets, « reparer », second bootstrap,
# navigateur. Fichier sourcé par run-all.sh. Suppose la cible préparée par T1.
# shellcheck shell=bash

FICHE_SITE=/srv/site/LISEZ-MOI.txt
# Les commandes que le test tape dans de vrais terminaux (scénarios de
# tests/site/) : elles doivent être dans la fiche, telles quelles.
COMMANDES_DES_TERMINAUX=("cd" "cd site" "nano index.html" "tail -f /var/log/nginx/access.log")
# Ce que lance l'entrée « Navigateur Web » du menu du bureau, où la fiche fait
# cliquer le stagiaire, avec l'adresse qu'il tape ensuite dans le navigateur.
# Ce que lance l'entrée « Navigateur Web » du menu : sans adresse, comme le
# clic du stagiaire, puis avec l'adresse du site.
COMMANDE_DU_MENU="gtk-launch xfce4-web-browser"
COMMANDE_DU_MENU_AVEC_ADRESSE="gtk-launch xfce4-web-browser http://localhost"

deposer_tests_site() {
    cible "mkdir -p $DOSSIER_TESTS && chmod 0755 $DOSSIER_TESTS"
    scp -q "$RACINE/tests/pilote-pty.py" "$RACINE"/tests/site/* "$CIBLE:$DOSSIER_TESTS/"
    cible "chmod -R a+rX $DOSSIER_TESTS"
}

# Code de la réponse du site, demandé par le stagiaire : 200, 403, ou 000 quand
# personne ne répond.
code_du_site() {
    en_stagiaire "curl -g -s -o /dev/null --max-time 5 -w %{http_code} ${1:-http://localhost}" 2>/dev/null || true
}

# « actif activé PID » du service nginx.
etat_nginx() {
    # shellcheck disable=SC2016
    cible 'printf "%s %s %s\n" "$(systemctl is-active nginx)" "$(systemctl is-enabled nginx 2>/dev/null)" "$(systemctl show -p MainPID --value nginx)"' || true
}

# stagiaire_tape DOCUMENT COMMANDE... : le stagiaire tape des commandes, à
# condition qu'elles soient écrites telles quelles dans DOCUMENT (tests/site/taper.sh).
stagiaire_tape() {
    local document="$1" commande arguments=""
    shift
    for commande in "$@"; do
        arguments+=" \"$commande\""
    done
    en_stagiaire "bash $DOSSIER_TESTS/taper.sh $document$arguments"
}

t7_site() {
    titre "T7 : deuxième partie (site web, incidents, remise en état)"
    deposer_tests_site
    t7_depart
    t7_promotion_et_demarrage
    t7_page_et_journal
    t7_second_bootstrap
    t7_redemarrage
    t7_incidents
    t7_reparer
    t7_navigateur
    t7_favicon
    t7_fin
}

# Ce que le bootstrap laisse : nginx installé, arrêté, désactivé ; le site prêt.
t7_depart() {
    local sortie="$SORTIES/T7-depart.txt" commande absentes=0
    # Point de départ : stagiaire pas encore promu.
    cible 'sudo decouverte-admin retrograder' >/dev/null 2>&1 || true
    cible_script >"$sortie" 2>&1 <<'EOF' || true
echo "nginx : $(systemctl is-active nginx) $(systemctl is-enabled nginx 2>/dev/null)"
echo "paquet nginx : $(dpkg-query -W -f '${db:Status-Status}' nginx 2>&1)"
echo "prises en écoute sur le port 80 : $(sudo ss -Hltn 'sport = :80' | wc -l)"
echo "racine : $([ -d /srv/site ] && [ ! -L /srv/site ] && stat -c '%U:%G %a' /srv/site)"
echo "raccourci : $(sudo su - stagiaire -c 'readlink site')"
echo "page : $(sudo su - stagiaire -c 'stat -c "%U %a" site/index.html')"
echo "titre : $(sudo su - stagiaire -c 'grep "<h1>" site/index.html')"
echo "fiche : $(sudo su - stagiaire -c 'cmp /usr/local/share/decouverte/site/LISEZ-MOI.txt site/LISEZ-MOI.txt && echo identique au modèle')"
echo "journal : $(sudo su - stagiaire -c 'test -r /var/log/nginx/access.log && echo lisible par le stagiaire')"
echo "lignes de plus de 79 colonnes : $(cat /srv/site/LISEZ-MOI.txt /usr/local/share/decouverte/site/LISEZ-MOI.txt /usr/local/share/decouverte/tickets/ticket-1.txt /usr/local/share/decouverte/tickets/ticket-2.txt | LC_ALL=C.UTF-8 grep -cE '^.{80,}$')"
echo "lignes lues : $(cat /srv/site/LISEZ-MOI.txt /usr/local/share/decouverte/tickets/ticket-1.txt /usr/local/share/decouverte/tickets/ticket-2.txt | wc -l)"
EOF
    if grep -qx 'nginx : inactive disabled' "$sortie" && grep -qx 'paquet nginx : installed' "$sortie" \
        && grep -qx 'prises en écoute sur le port 80 : 0' "$sortie" && [[ $(code_du_site) == 000 ]]; then
        resultat T7 OK "après le bootstrap : nginx est installé, arrêté et désactivé, rien n'écoute sur le port 80"
    else
        resultat T7 KO "après le bootstrap : nginx n'est pas installé, arrêté et désactivé (voir T7-depart.txt)"
    fi
    if grep -qx 'racine : stagiaire:stagiaire 755' "$sortie" && grep -qx 'raccourci : /srv/site' "$sortie" \
        && grep -qx 'page : stagiaire 644' "$sortie" \
        && grep -qxF "titre : <h1>$PRENOM_TEST vous souhaite la bienvenue !</h1>" "$sortie" \
        && grep -qx 'fiche : identique au modèle' "$sortie" && grep -qx 'journal : lisible par le stagiaire' "$sortie"; then
        resultat T7 OK "racine /srv/site au stagiaire, raccourci « site », page de départ au prénom « $PRENOM_TEST », fiche LISEZ-MOI.txt, journal d'accès lisible par le stagiaire"
    else
        resultat T7 KO "site du stagiaire incomplet après le bootstrap (voir T7-depart.txt)"
    fi

    for commande in "${COMMANDES_DES_TERMINAUX[@]}"; do
        if ! grep -qxF -- "    $commande" "$RACINE/roles/site_web/files/LISEZ-MOI.txt"; then
            echo "commande tapée par le test mais absente de la fiche : $commande" >>"$sortie"
            absentes=$((absentes + 1))
        fi
    done
    if grep -qx 'lignes de plus de 79 colonnes : 0' "$sortie" && grep -qE '^lignes lues : [1-9][0-9]+$' "$sortie" && ((absentes == 0)); then
        resultat T7 OK "la fiche et les deux tickets tiennent en 79 colonnes ; les commandes que le test tape dans les terminaux sont écrites dans la fiche"
    else
        resultat T7 KO "fiche ou ticket : ligne de plus de 79 colonnes, ou commande du test absente de la fiche (voir T7-depart.txt)"
    fi

    # Avant la promotion, la commande de la fiche qui demande sudo est refusée.
    stagiaire_tape "$FICHE_SITE" "sudo systemctl start nginx" >"$SORTIES/T7-avant-promotion.txt" 2>&1 || true
    if grep -q "I'm sorry stagiaire" "$SORTIES/T7-avant-promotion.txt" && [[ $(etat_nginx) == "inactive disabled "* ]]; then
        resultat T7 OK "avant la promotion : « sudo systemctl start nginx » est refusé au stagiaire, nginx reste arrêté"
    else
        resultat T7 KO "avant la promotion : sudo n'est pas refusé au stagiaire, ou nginx a démarré (voir T7-avant-promotion.txt)"
    fi
}

# Promotion, puis étapes 1 et 2 de la fiche : démarrer et activer nginx.
t7_promotion_et_demarrage() {
    local sortie="$SORTIES/T7-fiche-demarrage.txt" attente ecoute adresse dehors
    # Une session du stagiaire ouverte AVANT la promotion : elle attend le grade,
    # puis tape les commandes de la fiche. sudo doit accepter son mot de passe
    # sans qu'il ait à rouvrir sa session.
    # La session dit elle-même, à son ouverture, si la promotion a déjà eu lieu
    # (la marque « promu » est retirée par le « retrograder » de t7_depart et
    # créée par « promouvoir ») : la promotion n'est lancée qu'après cette ligne.
    en_stagiaire "if test -e /var/lib/decouverte/promu; then echo \"session ouverte APRES la promotion\"; else echo \"session ouverte avant la promotion\"; fi; for i in \$(seq 1 60); do test -e /var/lib/decouverte/promu && break; sleep 1; done; sleep 1; bash $DOSSIER_TESTS/taper.sh $FICHE_SITE \"systemctl status nginx\" \"sudo systemctl start nginx\" \"systemctl status nginx\" \"sudo systemctl enable nginx\"" \
        >"$sortie" 2>&1 &
    attente=$!
    for _ in $(seq 1 30); do
        if grep -q '^session ouverte ' "$sortie" 2>/dev/null; then
            break
        fi
        sleep 1
    done
    # shellcheck disable=SC2016
    cible 'sudo decouverte-admin promouvoir; echo "code $?"; echo "groupes : $(id -nG stagiaire)"' >"$SORTIES/T7-promotion.txt" 2>&1 || true
    wait "$attente" || true

    if grep -qx 'code 0' "$SORTIES/T7-promotion.txt" && grep -qE '^groupes : .*\bsudo\b' "$SORTIES/T7-promotion.txt" \
        && grep -qF "less $FICHE_SITE" "$SORTIES/T7-promotion.txt"; then
        resultat T7 OK "promotion : le stagiaire entre dans le groupe sudo, et le message dit où est la suite (la fiche du site, et la commande pour la lire)"
    else
        resultat T7 KO "promotion : groupe sudo ou indication de la fiche absents (voir T7-promotion.txt)"
    fi

    if [[ $(etat_nginx) == "active enabled "* ]] && grep -qx 'session ouverte avant la promotion' "$sortie" \
        && [[ $(grep -c 'Active: inactive (dead)' "$sortie") -ge 1 ]] && [[ $(grep -c 'Active: active (running)' "$sortie") -ge 1 ]]; then
        resultat T7 OK "en tant que stagiaire, session ouverte avant la promotion, commandes des étapes 1 et 2 de la fiche (sudo avec son mot de passe) : nginx passe de inactive (dead) à active (running), puis est activé au démarrage"
    else
        resultat T7 KO "démarrage et activation de nginx par le stagiaire avec les commandes de la fiche (voir T7-fiche-demarrage.txt)"
    fi

    # Il n'écoute que sur la machine elle-même.
    ecoute=$(cible "sudo ss -Hltn 'sport = :80'" | awk '{ print $4 }' | LC_ALL=C sort | paste -sd' ') || true
    # shellcheck disable=SC2016
    adresse=$(cible 'ip -4 -o addr show scope global | awk "{ print \$4; exit }" | cut -d/ -f1') || true
    dehors=$(code_du_site "http://$adresse")
    {
        echo "prises en écoute sur le port 80 : $ecoute"
        echo "par l'adresse du réseau ($adresse) : code $dehors"
        echo "par 127.0.0.1 : code $(code_du_site http://127.0.0.1) ; par localhost : code $(code_du_site http://localhost)"
    } >"$SORTIES/T7-ecoute.txt"
    if [[ $ecoute == "127.0.0.1:80" && -n $adresse && $dehors == 000 ]] \
        && grep -q 'par 127.0.0.1 : code 200 ; par localhost : code 200' "$SORTIES/T7-ecoute.txt"; then
        resultat T7 OK "nginx n'écoute que sur 127.0.0.1:80 : http://localhost répond, et par l'adresse du réseau de la machine, rien ne répond"
    else
        resultat T7 KO "nginx n'écoute pas seulement sur la machine elle-même (voir T7-ecoute.txt)"
    fi
}

# Étapes 3 à 5 de la fiche : la page, sa modification avec nano, le journal d'accès.
t7_page_et_journal() {
    local code=0 pilote
    # Sans la sortie d'erreur : hors d'un terminal, curl y écrit sa progression.
    stagiaire_tape "$FICHE_SITE" "curl http://localhost" >"$SORTIES/T7-page.txt" 2>/dev/null || true
    if grep -qxF "<h1>$PRENOM_TEST vous souhaite la bienvenue !</h1>" "$SORTIES/T7-page.txt"; then
        resultat T7 OK "« curl http://localhost » tapé par le stagiaire : la page est servie, avec son prénom"
    else
        resultat T7 KO "la page servie ne porte pas le prénom du stagiaire (voir T7-page.txt)"
    fi

    # Étape 4 : nano dans un vrai terminal de 80 colonnes.
    en_stagiaire "PILOTE_LIGNES=24 PILOTE_COLONNES=80 python3 $DOSSIER_TESTS/pilote-pty.py /home/stagiaire $DOSSIER_TESTS/nano.scenario -- bash" \
        >"$SORTIES/T7-nano.txt" 2>&1 || code=$?
    stagiaire_tape "$FICHE_SITE" "curl http://localhost" >"$SORTIES/T7-page-modifiee.txt" 2>/dev/null || true
    if ((code == 0)) && grep -qxF "<p>Ligne ajoutée avec nano par le test T7.</p>" "$SORTIES/T7-page-modifiee.txt" \
        && grep -qxF "<h1>$PRENOM_TEST vous souhaite la bienvenue !</h1>" "$SORTIES/T7-page-modifiee.txt"; then
        resultat T7 OK "page modifiée par le stagiaire avec nano dans un vrai terminal (cd, cd site, nano index.html, Ctrl+O, Entrée, Ctrl+X), puis resservie avec sa modification"
    else
        resultat T7 KO "page modifiée avec nano : la modification n'est pas servie, code du pilote $code (voir T7-nano.txt et T7-page-modifiee.txt)"
    fi

    # Étape 5 : tail -f dans un vrai terminal. La visite est faite par le
    # stagiaire une fois tail lancé : elle doit apparaître d'elle-même.
    code=0
    en_stagiaire "PILOTE_LIGNES=24 PILOTE_COLONNES=200 python3 $DOSSIER_TESTS/pilote-pty.py /home/stagiaire $DOSSIER_TESTS/journal.scenario -- bash" \
        >"$SORTIES/T7-journal.txt" 2>&1 &
    pilote=$!
    for _ in $(seq 1 30); do
        if cible "pgrep -u stagiaire -f 'tail -f /var/log/nginx/access.log' >/dev/null"; then
            break
        fi
        sleep 1
    done
    sleep 2
    en_stagiaire "curl -s -o /dev/null http://localhost/?visite-en-direct-t7" || true
    wait "$pilote" || code=$?
    if ((code == 0)) && grep -qE 'GET /\?visite-en-direct-t7 HTTP/1\.1" 200 ' "$SORTIES/T7-journal.txt"; then
        resultat T7 OK "« tail -f /var/log/nginx/access.log » dans un terminal du stagiaire : sa visite y apparaît en direct (code 200), Ctrl+C rend la main"
    else
        resultat T7 KO "journal d'accès : la visite du stagiaire n'apparaît pas dans tail -f, code du pilote $code (voir T7-journal.txt)"
    fi
}

# Un second bootstrap, serveur démarré et page modifiée : rien n'est défait.
t7_second_bootstrap() {
    local code=0 avant apres
    local releve='sudo su - stagiaire -c "sha256sum site/index.html site/LISEZ-MOI.txt; readlink site"; systemctl show -p MainPID --value nginx; systemctl is-active nginx; systemctl is-enabled nginx'
    avant=$(cible "$releve" | paste -sd' ') || true
    lancer_bootstrap T7-second-bootstrap "" --prenom "$PRENOM_TEST" || code=$?
    apres=$(cible "$releve" | paste -sd' ') || true
    {
        echo "avant : $avant"
        echo "après : $apres"
    } >"$SORTIES/T7-second-bootstrap-etat.txt"
    if ((code == 0)) && grep -q "^BILAN : OK" "$SORTIES/T7-second-bootstrap.txt" \
        && grep -qE '^Ansible : .*changed=0 ' "$SORTIES/T7-second-bootstrap.txt" \
        && [[ -n $avant && $avant == "$apres" && $apres == *" active enabled" ]] \
        && grep -qxF "<p>Ligne ajoutée avec nano par le test T7.</p>" <(stagiaire_tape "$FICHE_SITE" "curl http://localhost" 2>/dev/null); then
        resultat T7 OK "second bootstrap, serveur démarré et page modifiée : bilan vert, changed=0, la page du stagiaire est gardée, nginx toujours démarré et activé (même processus)"
    else
        resultat T7 KO "second bootstrap avec le serveur démarré : code $code, $(grep -oE 'changed=[0-9]+' "$SORTIES/T7-second-bootstrap.txt" | tail -n 1), ou état du site changé (voir T7-second-bootstrap.txt et T7-second-bootstrap-etat.txt)"
    fi
}

# L'étape 2 de la fiche promet que nginx repart tout seul au démarrage de la
# machine : la cible est redémarrée, serveur activé et page modifiée.
t7_redemarrage() {
    local sortie="$SORTIES/T7-redemarrage.txt" demarrage_avant demarrage_apres page_avant page_apres etat code
    demarrage_avant=$(cible 'cat /proc/sys/kernel/random/boot_id') || true
    page_avant=$(en_stagiaire "sha256sum site/index.html" 2>&1 || true)
    cible 'sudo systemctl reboot' || true
    sleep 15
    "$RACINE/tools/lab-reset.sh" attendre
    for _ in $(seq 1 30); do
        if [[ $(etat_nginx) == "active "* ]]; then
            break
        fi
        sleep 2
    done
    demarrage_apres=$(cible 'cat /proc/sys/kernel/random/boot_id') || true
    etat=$(etat_nginx)
    code=$(code_du_site)
    page_apres=$(en_stagiaire "sha256sum site/index.html" 2>&1 || true)
    # Le redémarrage a vidé /tmp : les scripts de test sont à redéposer.
    deposer_tests_site
    {
        echo "identifiant de démarrage avant : $demarrage_avant ; après : $demarrage_apres"
        echo "nginx après le redémarrage : $etat ; http://localhost : code $code"
        echo "page avant : $page_avant"
        echo "page après : $page_apres"
    } >"$sortie"
    if [[ -n $demarrage_avant && -n $demarrage_apres && $demarrage_avant != "$demarrage_apres" ]] \
        && [[ $etat == "active enabled "* && $code == 200 && -n $page_avant && $page_avant == "$page_apres" ]]; then
        resultat T7 OK "après un redémarrage de la machine, nginx est reparti tout seul (étape 2 de la fiche) et sert la page modifiée par le stagiaire"
    else
        resultat T7 KO "après un redémarrage : nginx « $etat », code $code, ou page changée (voir T7-redemarrage.txt)"
    fi
}

# t7_incident NUMÉRO SYMPTÔME : déclenchement par l'encadrant, symptôme constaté
# par le stagiaire, ticket, solution du ticket tapée par le stagiaire, retour à
# la normale.
t7_incident() {
    local numero="$1" symptome="$2" libelle="$3" sortie="$SORTIES/T7-incident-$1.txt"
    local code_panne ticket verification code_apres droits
    cible "sudo decouverte-admin incident $numero; echo \"code \$?\"" >"$sortie" 2>&1 || true
    code_panne=$(code_du_site)
    ticket=$(en_stagiaire "test -f tickets/ticket-$numero.txt && test ! -L tickets/ticket-$numero.txt && cmp /usr/local/share/decouverte/tickets/ticket-$numero.txt tickets/ticket-$numero.txt && stat -c %U tickets/ticket-$numero.txt" 2>&1 || true)
    verification=$(cible 'sudo decouverte-admin verifier | tail -n 1' 2>&1 || true)
    {
        echo "--- symptôme constaté par le stagiaire : code $code_panne (attendu : $symptome)"
        echo "--- ticket tickets/ticket-$numero.txt, identique au modèle, propriétaire : $ticket"
        echo "--- decouverte-admin verifier pendant la panne : $verification"
        echo "--- le stagiaire tape la solution de son ticket"
        en_stagiaire "bash $DOSSIER_TESTS/taper.sh --solution tickets/ticket-$numero.txt" || echo "(code $?)"
    } >>"$sortie" 2>&1
    code_apres=$(code_du_site)
    droits=$(en_stagiaire "stat -c %a /srv/site/index.html" 2>&1 || true)
    echo "--- après la correction : code $code_apres, droits de la page $droits, nginx $(etat_nginx)" >>"$sortie"
    if grep -q "^OK  Incident $numero lancé" "$sortie" && grep -qx 'code 0' "$sortie" \
        && [[ $code_panne == "$symptome" && $ticket == stagiaire && $verification == *" 0 KO" && $code_apres == 200 && $droits == 644 ]]; then
        resultat T7 OK "incident $numero ($libelle) : lancé par l'encadrant, symptôme constaté par le stagiaire (code $code_panne), ticket déposé chez lui, solution du ticket tapée par lui, le site répond de nouveau (200) ; verifier sans KO pendant la panne"
    else
        resultat T7 KO "incident $numero ($libelle) : symptôme $code_panne (attendu $symptome), ticket « $ticket », après correction $code_apres (voir T7-incident-$numero.txt)"
    fi
}

t7_incidents() {
    local sortie="$SORTIES/T7-incidents-refus.txt"
    t7_incident 1 000 "serveur arrêté"
    t7_incident 2 403 "page interdite"

    # Un incident ne se lance que sur un site en état, et sous un numéro connu.
    cible_script >"$sortie" 2>&1 <<'EOF' || true
sudo systemctl stop nginx
echo "--- incident 2 alors que le serveur est arrêté"
sudo decouverte-admin incident 2; echo "incident 2 : code $?"
echo "droits de la page : $(stat -c %a /srv/site/index.html)"
sudo systemctl start nginx
echo "--- numéro inconnu, puis sans numéro"
sudo decouverte-admin incident 3; echo "incident 3 : code $?"
sudo decouverte-admin incident; echo "sans numéro : code $?"
echo "--- état du site vu par l'encadrant"
sudo decouverte-admin etat | grep '^Site web'
EOF
    if grep -q '^KO  Incident 2 non lancé' "$sortie" && grep -qx 'incident 2 : code 1' "$sortie" \
        && grep -qx 'droits de la page : 644' "$sortie" && grep -qx 'incident 3 : code 2' "$sortie" \
        && grep -qx 'sans numéro : code 2' "$sortie"; then
        resultat T7 OK "un incident demandé sur un site déjà en panne est refusé sans rien casser de plus ; un numéro inconnu ou absent est refusé"
    else
        resultat T7 KO "refus d'un incident (site déjà en panne, numéro inconnu) : voir T7-incidents-refus.txt"
    fi
    if grep -qx 'Site web  : serveur démarré, lancé au démarrage, http://localhost répond 200' "$sortie"; then
        resultat T7 OK "decouverte-admin etat montre l'état du site : serveur démarré, lancé au démarrage, réponse 200"
    else
        resultat T7 KO "decouverte-admin etat ne montre pas l'état du site (voir T7-incidents-refus.txt)"
    fi
}

# « reparer » depuis des états abîmés, sans rien toucher de ce qui est à root.
t7_reparer() {
    local sortie="$SORTIES/T7-reparer.txt" avant apres
    cible "bash $DOSSIER_TESTS/reparer-etats.sh $PRENOM_TEST" >"$sortie" 2>&1 || true
    avant=$(sed -n 's/^root avant : //p' "$sortie")
    apres=$(sed -n 's/^root après : //p' "$sortie")
    if grep -qE '^BILAN des états abîmés : 1[0-9] OK, 0 KO$' "$sortie" && ! grep -q '^KO' "$sortie" \
        && ! grep -qE '^reparer : code [^0]' "$sortie"; then
        resultat T7 OK "reparer depuis des états abîmés (serveur arrêté et désactivé, page en 000, page effacée, raccourci remplacé par un fichier, tickets remplacé par un lien vers un dossier de root, page créée avec sudo, nginx lancé à la main hors de son service, tout à la fois) : $(sed -n 's/^BILAN des états abîmés : \([0-9]*\) OK.*/\1/p' "$sortie") contrôles passés, le site revient chaque fois à l'état nominal"
    else
        resultat T7 KO "reparer depuis des états abîmés : $(grep -c '^KO' "$sortie") contrôle(s) en échec (voir T7-reparer.txt)"
    fi
    if [[ -n $avant && $avant == "$apres" ]]; then
        resultat T7 OK "pendant ces réparations, rien de ce qui est à root n'a changé (même empreinte avant et après), liens vers /etc/sudoers.d, /etc/shadow et le coffre compris"
    else
        resultat T7 KO "reparer a modifié quelque chose qui appartient à root, ou l'empreinte n'a pas pu être relevée (voir T7-reparer.txt)"
    fi
}

# Étape 3 de la fiche dans une vraie session Xfce du stagiaire, sur un écran
# virtuel : l'entrée « Navigateur Web » du menu doit ouvrir le navigateur de la
# machine, quel qu'il soit (installation minimale ou complète), et le
# navigateur demander la page. L'écran virtuel est relevé deux fois : le menu
# ouvert (T7-menu.png), puis le navigateur (T7-navigateur.png). Installe xvfb
# sur la cible : ce contrôle passe à la fin de T7.
t7_navigateur() {
    local sortie="$SORTIES/T7-navigateur.txt" capture=/tmp/t7-navigateur.xwd capture_menu=/tmp/t7-menu.xwd nom
    local premiere="$COMMANDE_DU_MENU_AVEC_ADRESSE" ouverture="sur l'adresse http://localhost qu'on lui donne, deux fois"
    # Le navigateur léger posé par le bootstrap doit s'ouvrir de lui-même sur
    # le site : la première visite se fait alors sans adresse, comme le clic.
    if cible 'test -x /usr/bin/epiphany && ! test -e /usr/bin/firefox && ! test -e /snap/bin/firefox'; then
        premiere="$COMMANDE_DU_MENU"
        ouverture="de lui-même sur http://localhost (sans adresse, comme le clic du stagiaire), puis sur cette adresse quand on la lui donne"
        # Sans remise à zéro (T7 rejoué seul), ce navigateur rouvrirait les
        # onglets de son passage précédent, et non sa page d'accueil : le
        # stagiaire efface la session enregistrée.
        en_stagiaire "rm -f .local/share/epiphany/session_state.xml" >/dev/null 2>&1 || true
    fi
    {
        cible 'command -v xvfb-run >/dev/null || sudo DEBIAN_FRONTEND=noninteractive apt-get install -y -q --no-install-recommends xvfb xauth >/dev/null 2>&1; command -v xvfb-run' || echo "xvfb absent"
        echo "navigateurs installés : $(cible 'ls /usr/bin/epiphany /usr/bin/firefox /snap/bin/firefox 2>/dev/null' | paste -sd' ')"
        echo "entrée du menu : $(cible 'grep -m1 "^Name\[fr\]=" /usr/share/applications/xfce4-web-browser.desktop; grep -c "^favorites=xfce4-web-browser.desktop" /etc/xdg/xdg-xubuntu/xfce4/whiskermenu/defaults.rc' | paste -sd' ')"
        cible "sudo timeout 300 systemd-run --quiet --machine=stagiaire@.host --user --pipe --wait --collect bash $DOSSIER_TESTS/navigateur.sh '$premiere' $capture $capture_menu '$COMMANDE_DU_MENU_AVEC_ADRESSE'" || echo "(code $?)"
    } >"$sortie" 2>&1
    for nom in navigateur menu; do
        if scp -q "$CIBLE:/tmp/t7-$nom.xwd" "$SORTIES/.t7-$nom.xwd" 2>/dev/null \
            && python3 "$RACINE/tests/xwd-en-png.py" "$SORTIES/.t7-$nom.xwd" "$SORTIES/T7-$nom.png" >>"$sortie" 2>&1; then
            echo "écran virtuel relevé : T7-$nom.png" >>"$sortie"
        fi
        rm -f "$SORTIES/.t7-$nom.xwd"
    done
    find "$RACINE/tests" -name __pycache__ -type d -prune -exec rm -rf {} +
    if grep -qx 'session Xfce : démarrée' "$sortie" && grep -qx 'entrée du menu : Name\[fr\]=Navigateur Web 1' "$sortie" \
        && [[ $(grep -cE '"GET / HTTP/[0-9.]+" 200 .*Mozilla' "$sortie") -eq 2 ]] \
        && ! grep -qE '"GET / HTTP/[0-9.]+" 304 ' "$sortie" \
        && [[ -s $SORTIES/T7-navigateur.png && -s $SORTIES/T7-menu.png ]]; then
        resultat T7 OK "dans une session Xfce du stagiaire (écran virtuel), l'entrée « Navigateur Web » du menu ouvre le navigateur de la machine, $ouverture : deux visites, deux réponses 200 dans le journal d'accès ; écran relevé dans T7-menu.png et T7-navigateur.png"
    else
        resultat T7 KO "l'entrée « Navigateur Web » du menu n'ouvre pas le site dans un navigateur (voir T7-navigateur.txt)"
    fi
}

# Un navigateur réclame aussi /favicon.ico, que le site n'a pas. Après les
# visites du vrai navigateur, puis une demande directe : réponse vide, et
# aucune ligne dans le journal d'accès, que le stagiaire suit à l'étape 5 de
# la fiche (il prendrait un « 404 » pour une panne).
t7_favicon() {
    local sortie="$SORTIES/T7-favicon.txt"
    {
        echo "/favicon.ico : code $(code_du_site http://localhost/favicon.ico)"
        echo "lignes du journal d'accès : $(en_stagiaire "grep -c . /var/log/nginx/access.log" 2>&1 || true)"
        echo "dont lignes favicon : $(en_stagiaire "grep -c favicon /var/log/nginx/access.log" 2>&1 || true)"
    } >"$sortie"
    if grep -qx '/favicon.ico : code 204' "$sortie" && grep -qE "^lignes du journal d'accès : [1-9][0-9]*$" "$sortie" \
        && grep -qx 'dont lignes favicon : 0' "$sortie"; then
        resultat T7 OK "/favicon.ico, que les navigateurs réclament : réponse vide (204) ; après les visites du navigateur et cette demande, aucune ligne favicon dans le journal d'accès que suit le stagiaire"
    else
        resultat T7 KO "/favicon.ico ne répond pas 204, ou laisse une ligne dans le journal d'accès (voir T7-favicon.txt)"
    fi
}

# La cible est rendue comme le bootstrap l'avait laissée : stagiaire pas promu,
# nginx arrêté et désactivé, page de départ.
t7_fin() {
    local sortie="$SORTIES/T7-fin.txt"
    cible_script >"$sortie" 2>&1 <<'EOF' || true
sudo pkill -u stagiaire -f 'epiphany|firefox|WebKit' || true
sudo su - stagiaire -c 'rm -f /srv/site/index.html'
sudo decouverte-admin reparer
sudo decouverte-admin retrograder
sudo systemctl disable --now nginx >/dev/null 2>&1
echo "nginx : $(systemctl is-active nginx) $(systemctl is-enabled nginx 2>/dev/null)"
echo "groupes de stagiaire : $(id -nG stagiaire)"
sudo decouverte-admin verifier | tail -n 1
EOF
    if grep -qx 'nginx : inactive disabled' "$sortie" && ! grep -qE '^groupes de stagiaire : .*\bsudo\b' "$sortie" \
        && [[ $(tail -n 1 "$sortie") == *" 0 KO" ]]; then
        resultat T7 OK "fin de T7 : stagiaire rétrogradé, nginx arrêté et désactivé, page de départ reposée, decouverte-admin verifier sans KO"
    else
        resultat T7 KO "fin de T7 : la cible n'est pas rendue dans son état de départ (voir T7-fin.txt)"
    fi
}
