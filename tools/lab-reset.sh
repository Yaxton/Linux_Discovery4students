#!/usr/bin/env bash
# lab-reset.sh : remet la VM cible du lab à son snapshot propre et attend son SSH.
#
# Usage :
#   tools/lab-reset.sh            remise à zéro, démarrage, attente du SSH
#   tools/lab-reset.sh attendre   attend seulement que le SSH de la cible réponde
#   tools/lab-reset.sh cible      affiche l'alias SSH de la cible
#   tools/lab-reset.sh base       affiche la description de la base de test
#   tools/lab-reset.sh rapport    affiche le nom du rapport publié pour cette base
#
# Les paramètres du lab sont dans .env.lab (non versionné, voir .env.lab.exemple).
# Ce script est le seul à lire ce fichier. La variable LAB_ENV désigne un autre
# fichier de paramètres, pour tester sur une seconde base (autre snapshot).
set -Eeuo pipefail

RACINE=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
ENV_LAB="${LAB_ENV:-$RACINE/.env.lab}"
DELAI_SSH=240

charger_parametres() {
    if [[ ! -r $ENV_LAB ]]; then
        echo "Fichier .env.lab absent : copie .env.lab.exemple et adapte-le." >&2
        exit 2
    fi
    # shellcheck source=/dev/null
    . "$ENV_LAB"
    : "${LAB_MODE:?LAB_MODE manque dans .env.lab}"
    : "${LAB_CIBLE:?LAB_CIBLE manque dans .env.lab}"
}

attendre_ssh() {
    local debut
    debut=$(date +%s)
    until ssh -o BatchMode=yes -o ConnectTimeout=5 "$LAB_CIBLE" true </dev/null 2>/dev/null; do
        if (($(date +%s) - debut > DELAI_SSH)); then
            echo "KO  Pas de SSH sur la cible après $DELAI_SSH secondes." >&2
            return 1
        fi
        sleep 3
    done
    echo "OK  SSH de la cible prêt en $(($(date +%s) - debut)) s."
}

remettre_a_zero() {
    case "$LAB_MODE" in
        ssh)
            : "${LAB_HYPERVISEUR:?LAB_HYPERVISEUR manque dans .env.lab}"
            : "${LAB_VMID:?LAB_VMID manque dans .env.lab}"
            : "${LAB_SNAPSHOT:?LAB_SNAPSHOT manque dans .env.lab}"
            [[ $LAB_VMID =~ ^[0-9]+$ ]] || {
                echo "LAB_VMID doit être un nombre." >&2
                exit 2
            }
            [[ $LAB_SNAPSHOT =~ ^[A-Za-z][A-Za-z0-9_-]*$ ]] || {
                echo "LAB_SNAPSHOT : nom de snapshot refusé." >&2
                exit 2
            }
            echo "Retour de la VM $LAB_VMID au snapshot '$LAB_SNAPSHOT'..."
            ssh -o BatchMode=yes "$LAB_HYPERVISEUR" "qm rollback $LAB_VMID $LAB_SNAPSHOT && qm start $LAB_VMID" </dev/null >/dev/null
            ;;
        manuel)
            echo "Remets la VM cible à son snapshot propre, démarre-la, puis appuie sur Entrée."
            read -r _
            ;;
        *)
            echo "LAB_MODE inconnu : $LAB_MODE (attendu : ssh ou manuel)." >&2
            exit 2
            ;;
    esac
}

charger_parametres
case "${1:-reset}" in
    reset)
        remettre_a_zero
        attendre_ssh
        ;;
    attendre)
        attendre_ssh
        ;;
    cible)
        printf '%s\n' "$LAB_CIBLE"
        ;;
    base)
        printf '%s\n' "${LAB_BASE:-non décrite}"
        ;;
    rapport)
        LAB_RAPPORT="${LAB_RAPPORT:-rapport-tests.md}"
        [[ $LAB_RAPPORT =~ ^rapport-tests(-[a-z-]+)?\.md$ ]] || {
            echo "LAB_RAPPORT : nom attendu de la forme rapport-tests-xxx.md (minuscules et tirets seulement)." >&2
            exit 2
        }
        printf '%s\n' "$LAB_RAPPORT"
        ;;
    *)
        echo "Usage : $0 [reset|attendre|cible|base|rapport]" >&2
        exit 2
        ;;
esac
