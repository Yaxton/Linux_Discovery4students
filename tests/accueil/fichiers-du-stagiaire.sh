#!/usr/bin/env bash
# Contrôle, depuis une session du stagiaire, le mémo, le fichier LISEZ-MOI et
# les commandes de la liste des gadgets. Une ligne OK ou ABSENT par contrôle.
set -uo pipefail

if cmp -s ~/memo-commandes.txt /usr/local/share/decouverte/memo-commandes.txt; then
    echo "OK le mémo du dossier personnel est celui qu'affiche aide"
fi
if grep -q gameshell ~/LISEZ-MOI.txt && grep -q mission ~/LISEZ-MOI.txt; then
    echo "OK LISEZ-MOI.txt présente gameshell et mission"
fi
cowsay Bonjour | tail -n 4
figlet Linux | head -n 3
for commande in cowsay sl cmatrix figlet lolcat fortune htop tree curl; do
    if command -v "$commande" >/dev/null; then
        echo "OK commande $commande"
    else
        echo "ABSENT $commande"
    fi
done
