#!/usr/bin/env bash
# navigateur.sh : ouvre le site dans le navigateur de la machine, depuis une
# vraie session Xfce du stagiaire, dans un écran virtuel (Xvfb), puis relève
# cet écran.
#
# À lancer sur la cible dans une session utilisateur du stagiaire :
#   sudo systemd-run --machine=stagiaire@.host --user --pipe --wait --collect \
#       bash navigateur.sh "COMMANDE" /tmp/navigateur.xwd /tmp/menu.xwd ["SECONDE"]
#
# La session est lancée par le script qu'utilise l'écran de connexion
# (lightdm-session), avec les variables qu'il pose pour la session « Xubuntu ».
# Le menu du bureau est d'abord ouvert et relevé (la fiche y fait cliquer sur
# « Navigateur Web »). COMMANDE, puis SECONDE (la même par défaut), sont
# ensuite lancées avec l'environnement de cette session. La preuve attendue :
# deux lignes du journal d'accès de nginx écrites par un navigateur
# (« Mozilla »), toutes en 200.
set -uo pipefail

JOURNAL=/var/log/nginx/access.log

# Nombre de demandes de la page d'accueil faites par un navigateur.
visites_de_navigateur() {
    grep -c '"GET / HTTP.*Mozilla' "$JOURNAL" 2>/dev/null || true
}

dans_l_ecran() {
    local commandes=("$1" "$4") commande capture="$2" capture_menu="$3" pid avant environnement=() attente visite
    /usr/sbin/lightdm-session startxfce4 >/dev/null 2>&1 &
    for _ in $(seq 1 60); do
        if pgrep -u "$USER" -x xfce4-panel >/dev/null; then
            break
        fi
        sleep 1
    done
    pid=$(pgrep -u "$USER" -n -x xfce4-panel) || {
        echo "session Xfce : pas démarrée"
        return 1
    }
    # Le bureau finit de se mettre en place.
    sleep 8
    echo "session Xfce : démarrée"
    mapfile -d '' -t environnement <"/proc/$pid/environ"
    printf '%s\n' "${environnement[@]}" | grep -E '^(DESKTOP_SESSION|XDG_CURRENT_DESKTOP|XDG_CONFIG_DIRS)=' | sort

    # Le menu du bureau, tel que le stagiaire le voit en cliquant en haut à gauche.
    env -i "${environnement[@]}" xfce4-popup-whiskermenu >/dev/null 2>&1
    sleep 3
    xwd -root -silent -out "$capture_menu" && echo "capture du menu : $capture_menu"

    avant=$(visites_de_navigateur)
    for visite in 1 2; do
        commande=${commandes[visite - 1]}
        echo "\$ $commande"
        # $1 est celui du bash lancé ici.
        # shellcheck disable=SC2016
        env -i "${environnement[@]}" bash -c 'cd; eval "$1" >/dev/null 2>&1; echo "commande : code $?"' bash "$commande"
        for attente in $(seq 1 90); do
            if (($(visites_de_navigateur) >= avant + visite)); then
                break
            fi
            sleep 1
        done
        echo "attente de la visite $visite : $attente s"
        # Le temps que la page s'affiche.
        sleep 6
    done
    xwd -root -silent -out "$capture" && echo "capture : $capture"
    echo "--- programmes lancés avec l'adresse du site"
    pgrep -u "$USER" -af 'http://localhost' | grep -v 'navigateur.sh' | cut -c1-160
    echo "--- visites de navigateur dans le journal d'accès"
    grep '"GET / HTTP.*Mozilla' "$JOURNAL" | tail -n +"$((avant + 1))" | cut -c1-200
}

if [[ ${1:-} == --dans-l-ecran ]]; then
    dans_l_ecran "$2" "$3" "$4" "$5"
    exit $?
fi

commande="${1:?commande attendue}"
capture="${2:?fichier de capture attendu}"
capture_menu="${3:?fichier de capture du menu attendu}"
seconde="${4:-$commande}"
export DESKTOP_SESSION=xubuntu XDG_CURRENT_DESKTOP=XFCE XDG_SESSION_DESKTOP=xubuntu GDMSESSION=xubuntu XDG_SESSION_TYPE=x11
cd "$HOME" || exit 1
rm -f -- "$capture" "$capture_menu"
xvfb-run -a -s "-screen 0 1280x800x24" bash "$0" --dans-l-ecran "$commande" "$capture" "$capture_menu" "$seconde"
