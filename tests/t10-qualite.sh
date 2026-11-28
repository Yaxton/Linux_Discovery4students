# T10 : qualité du code, sur la machine de dev. Fichier sourcé par run-all.sh.
# shellcheck shell=bash

# Liste les scripts shell du dépôt (extension .sh ou première ligne en #!...sh),
# hors code tiers.
scripts_shell() {
    local fichier
    git -C "$RACINE" ls-files -co --exclude-standard | while read -r fichier; do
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
