# Contrôles des incidents simulés. Fichier lu par « decouverte-admin verifier ».
# Seulement ce que le provisioning garantit : ni l'état du site, ni les tickets
# déjà déposés chez le stagiaire.
# shellcheck shell=bash disable=SC2154

tickets_modeles_installes() {
    [[ -s $PARTAGE/tickets/ticket-1.txt && -s $PARTAGE/tickets/ticket-2.txt ]]
}

composant "incidents"
controle "la commande des incidents est réservée à root" a_pour_droits /usr/local/sbin/decouverte-incidents root:root 750
controle "les tickets des incidents 1 et 2 sont installés" tickets_modeles_installes
