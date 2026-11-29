# Contrôles du site web. Fichier lu par « decouverte-admin verifier ».
# Seulement ce que le provisioning garantit. L'état du serveur (démarré ou
# non, activé ou non) et le contenu du site appartiennent au stagiaire, et un
# incident a le droit de les changer : ils ne sont pas contrôlés ici.
# shellcheck shell=bash disable=SC2154

# Toutes les lignes « listen » de la configuration complète de nginx désignent
# la machine elle-même (127.0.0.1), port 80, et il y en a au moins une.
nginx_ecoute_en_local_seulement() {
    local lignes
    lignes=$(nginx -T 2>/dev/null | sed -n 's/^[[:space:]]*listen[[:space:]]\{1,\}\([^;]*\);.*/\1/p') || return 1
    [[ -n $lignes ]] || return 1
    ! grep -qvE '^127\.0\.0\.1:80( default_server)?$' <<<"$lignes"
}

# La racine du site : un vrai dossier, dont le stagiaire est propriétaire.
# Ses droits et son contenu sont son affaire.
racine_du_site_au_stagiaire() {
    [[ -d /srv/site && ! -L /srv/site ]] || return 1
    [[ $(stat -c %U /srv/site) == "$COMPTE" ]]
}

# Le droit de lecture vient du groupe adm. Le fichier est vraiment ouvert, sous
# l'identité du stagiaire : la commande « test -r » de cette distribution
# (coreutils uutils) ne tient pas compte des groupes secondaires et répond non.
journal_d_acces_lisible_par_le_stagiaire() {
    runuser -u "$COMPTE" -- bash -c 'exec 3</var/log/nginx/access.log'
}

site_par_defaut_retire() {
    [[ ! -e /etc/nginx/sites-enabled/default && ! -L /etc/nginx/sites-enabled/default ]]
}

modeles_du_site_installes() {
    [[ -s $PARTAGE/site/LISEZ-MOI.txt && -s $PARTAGE/site/page-de-depart.html && -r $LIB/site-stagiaire.sh ]]
}

composant "site web"
controle "le paquet nginx est installé" paquet_installe nginx
controle "la configuration de nginx est valide" nginx -t -q
controle "nginx n'écoute que sur la machine elle-même (127.0.0.1, port 80)" nginx_ecoute_en_local_seulement
controle "le site par défaut de nginx est retiré" site_par_defaut_retire
controle "la racine du site /srv/site appartient au stagiaire" racine_du_site_au_stagiaire
controle "le stagiaire peut lire le journal d'accès de nginx" journal_d_acces_lisible_par_le_stagiaire
controle "la commande de mise en place du site est réservée à root" a_pour_droits /usr/local/sbin/decouverte-site root:root 750
controle "la fiche et la page de départ modèles sont installées" modeles_du_site_installes
