#!/usr/bin/env bash
# ctf-mecanique.sh : éprouve la mécanique du CTF (mission, indice, valider,
# progression) au tout début du jeu. À lancer sur la cible, depuis le compte
# stagiaire, quand la progression est à zéro. Une ligne OK ou KO par contrôle.
set -uo pipefail

ETAT=/var/lib/decouverte/etat
NB_KO=0

# verifier_sortie <libellé> <code de retour attendu> <texte attendu> commande...
verifier_sortie() {
    local libelle="$1" code_attendu="$2" texte="$3" sortie code=0
    shift 3
    sortie=$("$@" 2>&1) || code=$?
    if [[ $code == "$code_attendu" && $sortie == *"$texte"* ]]; then
        echo "OK  $libelle"
    else
        echo "KO  $libelle (code $code au lieu de $code_attendu, ou texte « $texte » absent)"
        printf '%s\n' "$sortie" | head -n 5 | sed 's/^/    | /'
        NB_KO=$((NB_KO + 1))
    fi
}

egal() {
    if [[ $2 == "$3" ]]; then
        echo "OK  $1"
    else
        echo "KO  $1 (obtenu « $2 », attendu « $3 »)"
        NB_KO=$((NB_KO + 1))
    fi
}

egal "le jeu commence à l'entraînement" "$(cat "$ETAT/niveau")" 0
verifier_sortie "mission affiche l'entraînement et son code" 0 "premier-pas-linux" mission
verifier_sortie "progression affiche 0 sur 8" 0 "0 sur 8" progression
verifier_sortie "valider sans code : message clair" 1 "Il manque le code" valider
verifier_sortie "valider avec un mauvais code : message clair" 1 "Ce n'est pas le bon code" valider chat-lune-pomme
verifier_sortie "valider avec des caractères interdits : message clair" 1 "Un code ne contient que" valider 'été;ls'
verifier_sortie "valider avec des lettres accentuées : message clair" 1 "Un code ne contient que" valider été-lune-pomme
verifier_sortie "valider avec des chiffres tapés sans Maj : message clair" 1 "Un code ne contient que" valider 'éèé'
egal "un mauvais code ne fait pas avancer" "$(cat "$ETAT/niveau")" 0

verifier_sortie "premier indice" 0 "Indice 1 sur 3" indice
verifier_sortie "deuxième indice" 0 "Indice 2 sur 3" indice
verifier_sortie "troisième indice, avec la commande exacte" 0 "valider premier-pas-linux" indice
verifier_sortie "un quatrième appel redonne le troisième indice" 0 "Indice 3 sur 3" indice
egal "le compteur d'indices s'arrête à 3" "$(cat "$ETAT/indices")" 3

verifier_sortie "valider ignore la casse, les espaces autour, et accepte des espaces à la place des tirets" 0 "Mission 1 sur 8" valider '  PREMIER pas  LINUX  '
egal "le bon code fait passer à la mission 1" "$(cat "$ETAT/niveau")" 1
egal "le compteur d'indices repart de zéro" "$(cat "$ETAT/indices")" 0
verifier_sortie "valider avec le code d'un niveau déjà validé : message clair" 1 "déjà validé" valider premier-pas-linux
verifier_sortie "valider refuse un mauvais code tapé avec des espaces" 1 "Ce n'est pas le bon code" valider chat lune pomme
verifier_sortie "mission affiche la mission 1" 0 "Mission 1 sur 8 : Cachette" mission

if ((NB_KO > 0)); then
    echo "MECANIQUE : $NB_KO KO"
    exit 1
fi
echo "MECANIQUE : OK"
