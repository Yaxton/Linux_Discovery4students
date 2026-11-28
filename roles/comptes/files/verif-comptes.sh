# Contrôles des comptes. Fichier lu par « decouverte-admin verifier ».
# shellcheck shell=bash disable=SC2154

# Le stagiaire n'est dans le groupe sudo qu'après « decouverte-admin promouvoir ».
appartenance_sudo_conforme() {
    if [[ -e $ETAT/promu ]]; then
        membre_du_groupe "$COMPTE" sudo
    else
        pas_membre_du_groupe "$COMPTE" sudo
    fi
}

composant "comptes"
controle "le compte $COMPTE existe" id "$COMPTE"
controle "son shell est bash" bash -c "getent passwd '$COMPTE' | grep -q ':/bin/bash\$'"
controle "son mot de passe est posé" bash -c "passwd -S '$COMPTE' | grep -q '^$COMPTE P '"
controle "il est membre du groupe adm" membre_du_groupe "$COMPTE" adm
controle "son appartenance au groupe sudo correspond à son grade" appartenance_sudo_conforme
controle "son répertoire de progression lui appartient" a_pour_droits "$ETAT/etat" "$COMPTE:$COMPTE" 755
