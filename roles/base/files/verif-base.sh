# Contrôles du socle. Fichier lu par « decouverte-admin verifier ».
# shellcheck shell=bash disable=SC2154

composant "système"
controle "la locale fr_FR.UTF-8 existe" bash -c 'locale -a | grep -qix "fr_FR.utf8"'
controle "les mises à jour automatiques d'apt sont coupées (apt-daily)" inactif_et_desactive apt-daily.timer
controle "les mises à jour automatiques d'apt sont coupées (apt-daily-upgrade)" inactif_et_desactive apt-daily-upgrade.timer
controle "le dépôt /opt/decouverte est réservé à root" a_pour_droits /opt/decouverte root:root 700
controle "le journal du bootstrap est réservé à root" a_pour_droits /var/log/decouverte-bootstrap.log root:root 600
controle "le répertoire des secrets est réservé à root" a_pour_droits "$ETAT/secrets" root:root 700
controle "aucun fichier temporaire d'Ansible ne reste" test ! -e /root/.ansible

composant "paquets"
controle "la liste des paquets requis est en place" test -r "$PARTAGE/paquets-requis.txt"
if [[ -r $PARTAGE/paquets-requis.txt ]]; then
    while read -r paquet; do
        [[ -n $paquet ]] || continue
        controle "le paquet $paquet est installé" paquet_installe "$paquet"
    done <"$PARTAGE/paquets-requis.txt"
fi
