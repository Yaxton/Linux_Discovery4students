# Message d'accueil des terminaux du stagiaire. Fichier lu par son .bashrc dans
# les terminaux interactifs.
# shellcheck shell=bash

# Les commandes pour s'amuser (cowsay, sl...) sont dans /usr/games.
case ":$PATH:" in
    *:/usr/games:*) ;;
    *) PATH="$PATH:/usr/games" ;;
esac

if [ -z "${DECOUVERTE_ACCUEIL_VU:-}" ]; then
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
  Tab           complète ce que tu es en train de taper
  Flèche haut   rappelle la commande précédente
  Ctrl+C        arrête une commande qui ne répond plus
  aide          affiche le mémo des commandes
  gameshell     lance le jeu du matin        mission   lance la chasse aux codes

TEXTE
fi
