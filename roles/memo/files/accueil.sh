# Message d'accueil des terminaux du stagiaire. Fichier lu par /etc/bash.bashrc
# dans ses terminaux interactifs.
# shellcheck shell=bash

# Les commandes pour s'amuser (cowsay, sl...) sont dans /usr/games.
case ":$PATH:" in
    *:/usr/games:*) ;;
    *) PATH="$PATH:/usr/games" ;;
esac

# Si la machine passe par un proxy, les adresses locales (mission 8) n'y vont pas.
if [ -n "${http_proxy:-}${HTTP_PROXY:-}" ]; then
    decouverte_sans_proxy="${no_proxy:-${NO_PROXY:-}}"
    case ",$decouverte_sans_proxy," in
        *,localhost,*) ;;
        *) decouverte_sans_proxy="${decouverte_sans_proxy:+$decouverte_sans_proxy,}localhost,127.0.0.1,::1" ;;
    esac
    export no_proxy="$decouverte_sans_proxy" NO_PROXY="$decouverte_sans_proxy"
    unset decouverte_sans_proxy
fi

# Une seule fois par fenêtre, et pas dans le terminal du jeu GameShell.
if [ -z "${DECOUVERTE_ACCUEIL_VU:-}" ] && [ -z "${GSH_ROOT:-}" ]; then
    export DECOUVERTE_ACCUEIL_VU=1
    # Le prénom est lu dans les paramètres de la journée, jamais écrit dans ce script.
    decouverte_prenom=""
    if [ -r /etc/decouverte/decouverte.conf ]; then
        # shellcheck source=/dev/null
        decouverte_prenom=$(. /etc/decouverte/decouverte.conf && printf '%s' "${PRENOM:-}")
    fi
    printf '\n  \033[1mBonjour%s ! Bienvenue dans le terminal de ta machine Linux.\033[0m\n\n' "${decouverte_prenom:+ $decouverte_prenom}"
    unset decouverte_prenom
    cat <<'TEXTE'
  Tab           complète ce que tu tapes (touche à deux flèches, à gauche du A)
  Flèche haut   rappelle la commande précédente
  Ctrl+C        arrête une commande qui ne répond plus
  aide          affiche le mémo des commandes
  gameshell     lance le jeu du matin       mission   lance la chasse aux codes

TEXTE
fi
