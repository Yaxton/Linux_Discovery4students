# T10 : qualité du code, sur la machine de dev. Fichier sourcé par run-all.sh.
# shellcheck shell=bash

# Liste les scripts shell du dépôt (extension .sh ou première ligne en #!...sh),
# hors code tiers.
scripts_shell() {
    local fichier
    git -C "$RACINE" ls-files -co --exclude-standard | while read -r fichier; do
        [[ -f $RACINE/$fichier ]] || continue
        case "$fichier" in
            third_party/*) continue ;;
            *.sh)
                printf '%s\n' "$fichier"
                continue
                ;;
        esac
        if [[ -f $RACINE/$fichier ]] && head -n 1 "$RACINE/$fichier" | grep -qE '^#!.*\b(ba)?sh\b'; then
            printf '%s\n' "$fichier"
        fi
    done
}

# Forme des niveaux du CTF : énoncé court, trois indices, commande exacte dans le dernier.
controler_niveaux() {
    local dossier nb_ko=0 lignes sections commandes
    echo "--- niveaux du CTF"
    [[ $(sort -u "$RACINE/ctf/mots.txt" | wc -l) -ge 200 ]] || { echo "ctf/mots.txt : moins de 200 mots distincts"; nb_ko=1; }
    if grep -qvE '^[a-z]{3,10}$' "$RACINE/ctf/mots.txt"; then
        echo "ctf/mots.txt : mot hors format (minuscules sans accent, 3 à 10 lettres)"
        nb_ko=1
    fi
    for dossier in "$RACINE"/ctf/niveaux/[0-9][0-9]-*/; do
        lignes=$(grep -c . "$dossier/mission.txt")
        sections=$(($(grep -cE '^---[[:space:]]*$' "$dossier/indices.txt") + 1))
        commandes=$(awk 'BEGIN { n = 1 } /^---[[:space:]]*$/ { n++; next } n == 3 && /^    [^ ]/' "$dossier/indices.txt" | wc -l)
        echo "$(basename "$dossier") : énoncé de $lignes lignes, $sections indices, $commandes commande(s) dans l'indice 3"
        if ((lignes > 6 || sections != 3 || commandes < 1)) || [[ ! -s $dossier/niveau.conf || ! -s $dossier/secret.conf ]]; then
            nb_ko=1
        fi
        # La fenêtre du terminal fait 80 colonnes : au-delà de 79, une ligne est
        # coupée n'importe où, parfois au milieu d'une commande à recopier.
        if LC_ALL=C.UTF-8 grep -nE '^.{80,}$' "$dossier/mission.txt" "$dossier/indices.txt"; then
            echo "$(basename "$dossier") : ligne(s) de plus de 79 colonnes"
            nb_ko=1
        fi
    done
    ((nb_ko == 0))
}

# Textes de la deuxième partie lus par le stagiaire dans un terminal : la fiche
# du site web et les tickets des incidents. 79 colonnes au plus, et chaque
# ticket donne sa solution en commandes à recopier (lignes en retrait de quatre
# espaces après la ligne « Solution »), que le test T7 tape telles quelles.
controler_textes_du_site() {
    local fichier nb_ko=0 commandes
    echo "--- fiche du site web et tickets des incidents"
    for fichier in "$RACINE/roles/site_web/files/LISEZ-MOI.txt" "$RACINE"/roles/incidents/files/tickets/ticket-*.txt; do
        if LC_ALL=C.UTF-8 grep -nE '^.{80,}$' "$fichier"; then
            echo "${fichier#"$RACINE"/} : ligne(s) de plus de 79 colonnes"
            nb_ko=1
        fi
    done
    for fichier in "$RACINE"/roles/incidents/files/tickets/ticket-*.txt; do
        commandes=$(awk 'vu && /^    [^ ]/ { n++ } /^ Solution[[:space:]]*$/ { vu = 1 } END { print n + 0 }' "$fichier")
        echo "${fichier#"$RACINE"/} : $commandes commande(s) dans la solution"
        if ((commandes < 1)); then
            nb_ko=1
        fi
    done
    commandes=$(grep -cE '^    [^ ]' "$RACINE/roles/site_web/files/LISEZ-MOI.txt" || true)
    echo "roles/site_web/files/LISEZ-MOI.txt : $commandes commande(s) à taper"
    ((nb_ko == 0 && commandes >= 5))
}

# Règle du projet : ni tiret cadratin ni flèche Unicode dans les textes et la documentation.
controler_typographie() {
    local trouves
    echo "--- typographie"
    # Tiret cadratin, flèches simples puis doubles : la liste est dans lib.sh
    # (TYPO_GREP), écrite en octets, et sert aussi au rapport de chaque cycle.
    trouves=$(git -C "$RACINE" ls-files -co --exclude-standard | grep -vE '^(third_party/|SPEC\.md$|CLAUDE\.md$)' \
        | (cd "$RACINE" && LC_ALL=C xargs -d '\n' grep -n -I -F "${TYPO_GREP[@]}" 2>/dev/null) || true)
    if [[ -n $trouves ]]; then
        printf '%s\n' "$trouves"
        return 1
    fi
    echo "rien à signaler"
}

# La commande du jour J télécharge bootstrap.sh à une référence (branche ou
# étiquette), et bootstrap.sh clone le dépôt à sa référence par défaut : ce doit
# être la même partout, sinon le script d'une version installerait une autre version.
controler_reference() {
    local depot reference attendu trouves
    echo "--- référence publiée"
    # shellcheck disable=SC2016
    depot=$(sed -n 's|^ *DEPOT_URL="\${DECOUVERTE_REPO_URL:-https://github\.com/\(.*\)\.git}"$|\1|p' "$RACINE/bootstrap.sh")
    # shellcheck disable=SC2016
    reference=$(sed -n 's|^ *DEPOT_REF="\${DECOUVERTE_REF:-\(.*\)}"$|\1|p' "$RACINE/bootstrap.sh")
    echo "bootstrap.sh clone par défaut : dépôt « $depot », référence « $reference »"
    [[ -n $depot && -n $reference ]] || return 1
    attendu="raw.githubusercontent.com/$depot/$reference/bootstrap.sh"
    trouves=$(cd "$RACINE" && grep -ho 'raw\.githubusercontent\.com/[^ ]*' bootstrap.sh README.md docs/jour-J.md docs/depannage.md | sort | uniq -c)
    printf '%s\n' "$trouves"
    REFERENCE_PUBLIEE="$reference"
    [[ $(printf '%s\n' "$trouves" | sed 's/^ *[0-9]* //') == "$attendu" ]]
}

t10_qualite() {
    local sortie="$SORTIES/T10.txt" fichiers=() fichier nb_ko=0 configuration
    titre "T10 : qualité (bash -n, shellcheck, ansible --syntax-check, ansible-lint)"
    mapfile -t fichiers < <(scripts_shell)
    {
        echo "Scripts contrôlés : ${#fichiers[@]}"
        printf '  %s\n' "${fichiers[@]}"
    } >"$sortie"

    for fichier in "${fichiers[@]}"; do
        if ! bash -n "$RACINE/$fichier" >>"$sortie" 2>&1; then
            nb_ko=$((nb_ko + 1))
        fi
    done
    if ((nb_ko == 0)); then
        resultat T10 OK "bash -n : ${#fichiers[@]} scripts sans erreur de syntaxe"
    else
        resultat T10 KO "bash -n : $nb_ko script(s) en erreur"
    fi

    nb_ko=0
    while read -r fichier; do
        [[ -f $RACINE/$fichier ]] || continue
        if ! python3 -m py_compile "$RACINE/$fichier" >>"$sortie" 2>&1; then
            nb_ko=$((nb_ko + 1))
        fi
    done < <(git -C "$RACINE" ls-files -co --exclude-standard '*.py')
    find "$RACINE/tests" "$RACINE/tools" -name __pycache__ -type d -prune -exec rm -rf {} +
    if ((nb_ko == 0)); then
        resultat T10 OK "python3 -m py_compile : scripts Python sans erreur de syntaxe"
    else
        resultat T10 KO "python3 -m py_compile : $nb_ko script(s) en erreur"
    fi

    if controler_niveaux >>"$sortie" 2>&1; then
        resultat T10 OK "niveaux du CTF : énoncés de 6 lignes au plus, lignes de 79 colonnes au plus, trois indices, une commande dans le troisième"
    else
        resultat T10 KO "niveaux du CTF : forme incorrecte (voir T10.txt)"
    fi
    echo "--- mémo" >>"$sortie"
    if python3 "$RACINE/tools/build-memo.py" --verifier >>"$sortie" 2>&1 \
        && ! grep -qE '^.{80,}' "$RACINE/roles/memo/files/memo-commandes.txt"; then
        resultat T10 OK "mémo : les trois formes sont à jour avec leur source, lignes de 79 caractères au plus"
    else
        resultat T10 KO "mémo : fichiers générés pas à jour ou lignes trop longues (voir T10.txt)"
    fi
    if controler_textes_du_site >>"$sortie" 2>&1; then
        resultat T10 OK "fiche du site web et tickets : lignes de 79 colonnes au plus, chaque ticket donne sa solution en commandes"
    else
        resultat T10 KO "fiche du site web ou tickets : ligne trop longue, ou ticket sans solution (voir T10.txt)"
    fi
    if controler_typographie >>"$sortie" 2>&1; then
        resultat T10 OK "typographie : ni tiret cadratin ni flèche Unicode dans les textes"
    else
        resultat T10 KO "typographie : tiret cadratin ou flèche Unicode trouvés (voir T10.txt)"
    fi

    REFERENCE_PUBLIEE=""
    # Pas de sous-shell ici : la fonction renseigne REFERENCE_PUBLIEE.
    if controler_reference >>"$sortie" 2>&1; then
        resultat T10 OK "référence publiée : bootstrap.sh et les commandes de la documentation pointent tous sur « $REFERENCE_PUBLIEE »"
    else
        resultat T10 KO "référence publiée : bootstrap.sh et la documentation ne pointent pas sur la même référence (voir T10.txt)"
    fi

    echo "--- shellcheck $(shellcheck --version | sed -n 's/^version: //p')" >>"$sortie"
    if (cd "$RACINE" && timeout 300 shellcheck "${fichiers[@]}") >>"$sortie" 2>&1; then
        resultat T10 OK "shellcheck : aucun avertissement"
    else
        resultat T10 KO "shellcheck : avertissements (voir T10.txt)"
    fi

    # Si ansible.cfg fixait un inventaire, Ansible lirait le dépôt comme un
    # inventaire et exécuterait ses scripts : dans ce cas, ne surtout pas le lancer.
    echo "--- inventaire résolu par ansible.cfg" >>"$sortie"
    configuration=$(cd "$RACINE" && ANSIBLE_CONFIG="$RACINE/ansible.cfg" ANSIBLE_LOCAL_TEMP="$SORTIES/.ansible" \
        timeout 60 ansible-config dump --only-changed 2>&1) || true
    printf '%s\n' "$configuration" >>"$sortie"
    if [[ $configuration != *CONFIG_FILE* || $configuration == *DEFAULT_HOST_LIST* ]]; then
        resultat T10 KO "ansible.cfg fixe un inventaire ou n'a pas pu être lu : contrôles Ansible non lancés (ils pourraient exécuter les scripts du dépôt)"
        rm -rf "$SORTIES/.ansible"
        return 0
    fi
    resultat T10 OK "ansible.cfg ne fixe aucun inventaire"

    echo "--- ansible-playbook --syntax-check" >>"$sortie"
    if (cd "$RACINE" && ANSIBLE_CONFIG="$RACINE/ansible.cfg" ANSIBLE_LOCAL_TEMP="$SORTIES/.ansible" \
        timeout 300 ansible-playbook -i localhost, --syntax-check site.yml) >>"$sortie" 2>&1; then
        resultat T10 OK "ansible-playbook --syntax-check"
    else
        resultat T10 KO "ansible-playbook --syntax-check (voir T10.txt)"
    fi

    if command -v ansible-lint >/dev/null 2>&1; then
        echo "--- $(ansible-lint --version 2>/dev/null | head -n 1)" >>"$sortie"
        if (cd "$RACINE" && ANSIBLE_LOCAL_TEMP="$SORTIES/.ansible" timeout 600 ansible-lint --offline --nocolor site.yml roles) >>"$sortie" 2>&1; then
            resultat T10 OK "ansible-lint : aucun avertissement"
        else
            resultat T10 KO "ansible-lint : avertissements (voir T10.txt)"
        fi
    else
        resultat T10 OK "ansible-lint absent de cette machine : contrôle sauté"
    fi
    rm -rf "$SORTIES/.ansible"
}
