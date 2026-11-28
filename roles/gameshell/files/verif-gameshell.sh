# Contrôles de GameShell. Fichier lu par « decouverte-admin verifier ».
# shellcheck shell=bash disable=SC2154

archive_gameshell_intacte() {
    (cd "$PARTAGE/gameshell" && sha256sum --check --status SHA256SUMS)
}

composant "gameshell"
controle "l'archive du jeu est présente et intacte (empreinte de la version figée)" archive_gameshell_intacte
controle "la licence et la notice du jeu sont installées" test -s "$PARTAGE/gameshell/LICENSE" -a -s "$PARTAGE/gameshell/README.md"
controle "la commande gameshell est installée" test -x /usr/local/bin/gameshell
controle "un compilateur C est présent (missions sur les processus)" bash -c 'command -v gcc || command -v cc'
