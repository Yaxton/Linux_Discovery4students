# Contrôles du mémo et de l'accueil. Fichier lu par « decouverte-admin verifier ».
# shellcheck shell=bash disable=SC2154

MAISON_STAGIAIRE=$(getent passwd "$COMPTE" | cut -d: -f6) || MAISON_STAGIAIRE=/nonexistent

composant "mémo"
controle "le mémo des commandes est installé" test -s "$PARTAGE/memo-commandes.txt"
controle "la commande aide est installée" test -x /usr/local/bin/aide
controle "le mémo est dans le dossier du stagiaire" fichier_ordinaire "$MAISON_STAGIAIRE/memo-commandes.txt"
controle "le fichier LISEZ-MOI est dans le dossier du stagiaire" fichier_ordinaire "$MAISON_STAGIAIRE/LISEZ-MOI.txt"
controle "le message d'accueil des terminaux est en place" grep -q "/etc/decouverte/accueil.sh" /etc/bash.bashrc
