# Contrôles du CTF. Fichier lu par « decouverte-admin verifier ».
# shellcheck shell=bash disable=SC2154

commandes_du_stagiaire_installees() {
    local commande
    for commande in mission indice valider progression; do
        [[ -x /usr/local/bin/$commande ]] || return 1
    done
}

regles_sudo_valides() {
    visudo -cf /etc/sudoers.d/decouverte && a_pour_droits /etc/sudoers.d/decouverte root:root 440
}

composant "ctf"
controle "les commandes mission, indice, valider et progression sont installées" commandes_du_stagiaire_installees
controle "le moteur du jeu est réservé à root" a_pour_droits /usr/local/sbin/decouverte-ctf root:root 750
controle "les codes en clair sont réservés à root" a_pour_droits "$ETAT/secrets/codes" root:root 600
controle "les empreintes des codes sont en place" a_pour_droits "$ETAT/empreintes" root:root 644
controle "les règles sudo des missions sont valides et réservées à root" regles_sudo_valides
controle "la progression du stagiaire est en place" test -r "$ETAT/etat/niveau"
# Sans la liste des niveaux, aucun contrôle de niveau ne se ferait : c'est un KO.
liste_niveaux=$(/usr/local/sbin/decouverte-ctf lister 2>/dev/null) || liste_niveaux=""
controle "le moteur du jeu liste les niveaux" test -n "$liste_niveaux"
while read -r numero nom; do
    [[ -n $numero ]] || continue
    controle "niveau $numero (${nom#*-}) : matériel en place et empreinte cohérente" /usr/local/sbin/decouverte-ctf verifier "$numero"
done <<<"$liste_niveaux"
