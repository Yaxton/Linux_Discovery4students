# T3, T4 et T5 : CTF résolu par les indices, étanchéité des codes, redémarrage
# et remise à zéro. Fichier sourcé par run-all.sh. Suppose la cible préparée par T1.
# shellcheck shell=bash

# Dépose sur la cible les scripts de test lancés depuis le compte stagiaire.
deposer_tests_ctf() {
    cible "mkdir -p $DOSSIER_TESTS && chmod 0755 $DOSSIER_TESTS"
    scp -q "$RACINE/tests/solve.sh" "$RACINE/tests/ctf-mecanique.sh" "$RACINE/tests/etancheite.py" \
        "$RACINE/tests/pilote-pty.py" "$RACINE/tests/accueil/espion.scenario" "$CIBLE:$DOSSIER_TESTS/"
    cible "chmod -R a+rX $DOSSIER_TESTS"
}

# resoudre <nom de sortie> : lance le solveur, rend 0 si la progression finale est 8 sur 8.
resoudre() {
    en_stagiaire "bash $DOSSIER_TESTS/solve.sh" >"$SORTIES/$1.txt" 2>&1 || return 1
    grep -q '8 sur 8' "$SORTIES/$1.txt" && ! grep -q '^KO' "$SORTIES/$1.txt"
}

t3_ctf() {
    titre "T3 : mécanique du CTF, puis résolution par les commandes de l'indice 3"
    deposer_tests_ctf

    if en_stagiaire "bash $DOSSIER_TESTS/ctf-mecanique.sh" >"$SORTIES/T3-mecanique.txt" 2>&1; then
        resultat T3 OK "mission, indice, valider et progression : $(grep -c '^OK' "$SORTIES/T3-mecanique.txt") contrôles passés (cas d'erreur compris)"
    else
        resultat T3 KO "mécanique du CTF : $(grep -c '^KO' "$SORTIES/T3-mecanique.txt") contrôle(s) en échec (voir T3-mecanique.txt)"
    fi

    # État du jeu avant résolution : c'est celui que le stagiaire trouve en arrivant.
    t4_etancheite avant

    if resoudre T3-resolution; then
        resultat T3 OK "les 8 missions sont résolues avec les seules commandes de l'indice 3 : progression 8 sur 8"
    else
        resultat T3 KO "résolution du CTF incomplète (voir T3-resolution.txt)"
    fi
    if en_stagiaire mission 2>/dev/null | grep -q "$PRENOM_TEST"; then
        resultat T3 OK "après la mission 8, mission affiche le diplôme au prénom du stagiaire"
    else
        resultat T3 KO "le diplôme ne s'affiche pas avec le prénom après la mission 8"
    fi

    t3_terminal_etroit
    t4_etancheite après
}

# La mission 7 dans les conditions du stagiaire : un vrai terminal de 80
# colonnes. ps ne doit pas couper la ligne de commande avant le code.
t3_terminal_etroit() {
    en_stagiaire "PILOTE_COLONNES=80 python3 $DOSSIER_TESTS/pilote-pty.py /home/stagiaire $DOSSIER_TESTS/espion.scenario -- bash" 2>&1 \
        | sed -E 's/[a-z]{3,10}-[a-z]{3,10}-[a-z]{3,10}/<code masqué>/g' >"$SORTIES/T3-terminal-80-colonnes.txt" || true
    if grep -qF -- '--code-secret=<code masqué>' "$SORTIES/T3-terminal-80-colonnes.txt"; then
        resultat T3 OK "mission 7 dans un terminal de 80 colonnes : la commande de l'indice montre le code en entier"
    else
        resultat T3 KO "mission 7 dans un terminal de 80 colonnes : le code est coupé (voir T3-terminal-80-colonnes.txt)"
    fi
}

# Emplacements où les codes ont le droit d'apparaître : « NIVEAU règle » par ligne.
# $1 vaut « après » pour ajouter ceux qui n'existent qu'une fois le niveau résolu.
emplacements_prevus() {
    local niveau
    for niveau in $(cible 'sudo decouverte-ctf lister' | cut -d' ' -f1); do
        cible "sudo decouverte-ctf emplacements $niveau" | sed "s|^|$niveau |"
        if [[ $1 == après ]]; then
            cible "sudo decouverte-ctf emplacements $niveau apres" | sed "s|^|$niveau |"
        fi
    done
}

# endroit_permis NIVEAU ENDROIT LISTE : vrai si l'endroit trouvé est prévu.
endroit_permis() {
    local niveau="$1" endroit="$2" liste="$3" n regle
    while read -r n regle; do
        [[ $n == "$niveau" ]] || continue
        case "$regle" in
            fichier:*)
                if [[ $endroit == "$regle" ]]; then return 0; fi
                ;;
            sous:*)
                if [[ $endroit == "fichier:${regle#sous:}/"* ]]; then return 0; fi
                ;;
            processus)
                if [[ $endroit == processus:* ]]; then return 0; fi
                ;;
        esac
    done <<<"$liste"
    return 1
}

# t4_etancheite <avant|apres> : cherche chaque code en clair dans tout ce que
# le stagiaire peut lire, et compare aux emplacements prévus par les niveaux.
t4_etancheite() {
    local moment="$1" codes permis trouves sortie="$SORTIES/T4-$1.txt" niveau endroit nb_ko=0 nb_attendus=0
    titre "T4 : étanchéité des codes ($moment résolution)"
    codes=$(cible 'sudo decouverte-ctf codes-secrets')
    permis=$(emplacements_prevus "$moment")
    # Les codes voyagent sur l'entrée standard : ils ne sont écrits nulle part.
    trouves=$(printf '%s\n' "$codes" | ssh -o BatchMode=yes "$CIBLE" "sudo su - stagiaire -c 'python3 $DOSSIER_TESTS/etancheite.py'" 2>&1) || true
    {
        echo "Codes cherchés : $(printf '%s\n' "$codes" | grep -c .) (niveaux $(printf '%s\n' "$codes" | cut -d' ' -f1 | tr '\n' ' '))"
        echo "--- emplacements prévus par les niveaux"
        printf '%s\n' "$permis"
        echo "--- endroits où un code a été trouvé"
        printf '%s\n' "$trouves"
    } >"$sortie"

    if ! printf '%s\n' "$trouves" | grep -qx 'FIN'; then
        resultat T4 KO "$moment résolution : la recherche n'est pas allée au bout (voir T4-$moment.txt)"
        return 0
    fi
    # Chaque endroit trouvé doit être prévu par son niveau.
    while read -r niveau endroit; do
        [[ -n $niveau && $niveau != FIN ]] || continue
        if ! endroit_permis "$niveau" "$endroit" "$permis"; then
            echo "FUITE niveau $niveau : $endroit" >>"$sortie"
            nb_ko=$((nb_ko + 1))
        fi
    done <<<"$trouves"
    # Et chaque emplacement prévu doit avoir été vu : sinon la recherche est aveugle.
    while read -r niveau endroit; do
        [[ -n $niveau ]] || continue
        nb_attendus=$((nb_attendus + 1))
        if ! printf '%s\n' "$trouves" | grep -q "^$niveau "; then
            echo "NON VU niveau $niveau : $endroit" >>"$sortie"
            nb_ko=$((nb_ko + 1))
        fi
    done <<<"$permis"

    if ((nb_ko == 0)); then
        resultat T4 OK "$moment résolution : les codes n'apparaissent qu'aux $nb_attendus emplacements prévus"
    else
        resultat T4 KO "$moment résolution : $nb_ko écart(s) (voir T4-$moment.txt)"
    fi
}

# État observable de la machine, pour comparer avant et après un redémarrage.
etat_machine() {
    cible_script <<'SCRIPT'
for unite in espion.service vitrine.service apt-daily.timer apt-daily-upgrade.timer; do
    printf '%s actif=%s lance_au_demarrage=%s\n' "$unite" "$(systemctl is-active "$unite")" "$(systemctl is-enabled "$unite" 2>/dev/null)"
done
printf 'processus espion : %s\n' "$(pgrep -u espion -c bash)"
printf 'port 8080 : %s\n' "$(curl -s -o /dev/null -w '%{http_code}' http://localhost:8080)"
printf 'fichiers : %s\n' "$(sudo find /var/lib/decouverte /srv/coffre /srv/vitrine /var/log/decouverte /home/stagiaire/missions /etc/sudoers.d /etc/decouverte /usr/local/lib/decouverte /usr/local/share/decouverte -type f -print0 | sudo sort -z | sudo xargs -0 sha256sum | sha256sum | cut -d' ' -f1)"
printf 'groupes de stagiaire : %s\n' "$(id -nG stagiaire)"
SCRIPT
}

t5_reboot_reset() {
    local avant apres codes_avant codes_apres
    titre "T5 : redémarrage, remise à zéro, nouvelle résolution"
    local demarrage_avant demarrage_apres
    avant=$(etat_machine)
    demarrage_avant=$(cible 'cat /proc/sys/kernel/random/boot_id')
    cible 'sudo systemctl reboot' || true
    sleep 15
    "$RACINE/tools/lab-reset.sh" attendre
    sleep 10
    demarrage_apres=$(cible 'cat /proc/sys/kernel/random/boot_id')
    apres=$(etat_machine)
    # Le redémarrage a vidé /tmp : les scripts de test sont à redéposer.
    deposer_tests_ctf
    {
        echo "--- avant le redémarrage"
        printf '%s\n' "$avant"
        echo "--- après le redémarrage"
        printf '%s\n' "$apres"
        echo "--- service balise après le redémarrage (attendu : inactive)"
        cible 'systemctl is-active balise.service; ls /run/balise 2>&1' || true
        echo "--- decouverte-admin verifier"
        cible 'sudo decouverte-admin verifier' || true
    } >"$SORTIES/T5-redemarrage.txt" 2>&1
    if [[ -n $demarrage_avant && -n $demarrage_apres && $demarrage_avant != "$demarrage_apres" ]]; then
        resultat T5 OK "la cible a bien redémarré (identifiant de démarrage différent)"
    else
        resultat T5 KO "la cible n'a pas redémarré"
    fi
    if [[ -n $avant && $avant == "$apres" ]]; then
        resultat T5 OK "après redémarrage : mêmes services, mêmes processus, mêmes fichiers, progression conservée"
    else
        resultat T5 KO "l'état de la machine a changé au redémarrage (voir T5-redemarrage.txt)"
    fi
    # shellcheck disable=SC2016
    if cible 'test "$(systemctl is-active balise.service)" = inactive && test ! -e /run/balise/code.txt'; then
        resultat T5 OK "après redémarrage, le service balise est de nouveau arrêté et ne publie plus rien"
    else
        resultat T5 KO "après redémarrage, le service balise n'est pas arrêté"
    fi
    if grep -q '^BILAN : .* 0 KO' "$SORTIES/T5-redemarrage.txt"; then
        resultat T5 OK "après redémarrage, decouverte-admin verifier ne signale aucun KO"
    else
        resultat T5 KO "après redémarrage, decouverte-admin verifier signale des KO (voir T5-redemarrage.txt)"
    fi

    # Le stagiaire abîme des missions : dossier effacé, service arrêté, fichier supprimé.
    # Le moteur doit tout remettre en place sans changer les codes.
    codes_avant=$(cible 'sudo sha256sum /var/lib/decouverte/secrets/codes')
    {
        cible 'sudo rm -rf /home/stagiaire/missions/01-cachette && sudo systemctl stop espion.service && sudo rm -f /srv/coffre/code-secret.txt'
        echo "--- decouverte-admin verifier, missions abîmées"
        cible 'sudo decouverte-admin verifier | grep -E "^KO|^BILAN"' || true
        echo "--- decouverte-ctf installer"
        cible 'sudo decouverte-ctf installer' || true
        echo "--- decouverte-admin verifier, après remise en place"
        cible 'sudo decouverte-admin verifier | grep -E "^KO|^BILAN"' || true
    } >"$SORTIES/T5-reparation.txt" 2>&1
    codes_apres=$(cible 'sudo sha256sum /var/lib/decouverte/secrets/codes')
    if [[ $(grep -c '^KO' "$SORTIES/T5-reparation.txt") -eq 3 ]] && grep -q '^MODIFIE' "$SORTIES/T5-reparation.txt" \
        && [[ $(tail -n 1 "$SORTIES/T5-reparation.txt") == *" 0 KO" ]] && [[ -n $codes_avant && $codes_avant == "$codes_apres" ]]; then
        resultat T5 OK "trois missions abîmées sont détectées par verifier, puis remises en place par le moteur, sans changer les codes"
    else
        resultat T5 KO "missions abîmées : détection ou remise en place en défaut (voir T5-reparation.txt)"
    fi

    t5_liens_pieges

    codes_avant=$(cible 'sudo sha256sum /var/lib/decouverte/secrets/codes')
    cible 'sudo decouverte-admin reset' >"$SORTIES/T5-reset.txt" 2>&1 || true
    codes_apres=$(cible 'sudo sha256sum /var/lib/decouverte/secrets/codes')
    # shellcheck disable=SC2016
    if [[ -n $codes_avant && $codes_avant != "$codes_apres" ]] && cible 'test "$(cat /var/lib/decouverte/etat/niveau)" = 0'; then
        resultat T5 OK "decouverte-admin reset : nouveaux codes et progression à zéro"
    else
        resultat T5 KO "decouverte-admin reset n'a pas remis le jeu à zéro (voir T5-reset.txt)"
    fi
    if resoudre T5-resolution; then
        resultat T5 OK "après remise à zéro, les 8 missions sont de nouveau résolues par les indices"
    else
        resultat T5 KO "après remise à zéro, la résolution échoue (voir T5-resolution.txt)"
    fi
}

# Le stagiaire remplace des fichiers de son domaine (progression, dossier des
# missions) par des liens vers des fichiers de root. Ni le moteur ni les
# commandes de l'encadrant ne doivent suivre ces liens : rien de ce qui est à
# root ne change, aucun code ne s'affiche, et le domaine du stagiaire est refait.
t5_liens_pieges() {
    local sortie="$SORTIES/T5-liens.txt"
    cible_script >"$sortie" 2>&1 <<'EOF' || true
etat_de_root() {
    sudo stat -c '%U:%G %a %n' /srv/coffre /srv/coffre/code-secret.txt \
        /var/lib/decouverte/secrets /var/lib/decouverte/secrets/codes /etc/shadow | paste -sd' '
}
sudo su - stagiaire -c 'cd /var/lib/decouverte/etat && rm -f journal indices && ln -s /srv/coffre/code-secret.txt journal && ln -s /var/lib/decouverte/secrets/codes indices && rm -rf ~/missions && ln -s /srv/coffre ~/missions'
nature() {
    if sudo test -L "$1"; then echo lien; elif sudo test -f "$1"; then echo fichier; elif sudo test -d "$1"; then echo dossier; else echo autre; fi
}
domaine() {
    echo "$(nature /var/lib/decouverte/etat/journal) $(nature /var/lib/decouverte/etat/indices) $(nature /home/stagiaire/missions)"
}
echo "domaine piégé : $(domaine)"
echo "avant : $(etat_de_root)"
codes=$(sudo decouverte-ctf codes-secrets | cut -d' ' -f2)
sortie_etat=$(sudo decouverte-admin etat 2>&1)
if [[ -z $codes ]]; then
    echo "decouverte-admin etat : codes de référence introuvables"
elif grep -qFf <(printf '%s\n' "$codes") <<<"$sortie_etat"; then
    echo "decouverte-admin etat : UN CODE EST AFFICHÉ"
else
    echo "decouverte-admin etat : aucun code affiché"
fi
echo "--- decouverte-ctf installer"
sudo decouverte-ctf installer
echo "après : $(etat_de_root)"
echo "domaine refait : $(domaine) $(sudo stat -c '%U %a' /var/lib/decouverte/etat/journal /var/lib/decouverte/etat/indices /home/stagiaire/missions | paste -sd' ')"
echo "--- decouverte-admin verifier"
sudo decouverte-admin verifier | grep -E '^KO|^BILAN'
EOF
    if [[ $(sed -n 's/^avant : //p' "$sortie") == "$(sed -n 's/^après : //p' "$sortie")" ]] \
        && grep -q '^avant : root:root' "$sortie" \
        && grep -qx 'domaine piégé : lien lien lien' "$sortie" \
        && grep -qx 'decouverte-admin etat : aucun code affiché' "$sortie" \
        && grep -qx 'domaine refait : fichier fichier dossier stagiaire 644 stagiaire 644 stagiaire 755' "$sortie" \
        && [[ $(tail -n 1 "$sortie") == *" 0 KO" ]]; then
        resultat T5 OK "liens posés par le stagiaire vers des fichiers de root : rien n'est suivi, aucun code affiché, son domaine est refait"
    else
        resultat T5 KO "liens posés par le stagiaire : un fichier de root a changé, un code s'affiche ou le domaine n'est pas refait (voir T5-liens.txt)"
    fi
}
