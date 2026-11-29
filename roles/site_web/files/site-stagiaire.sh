#!/usr/bin/env bash
# site-stagiaire.sh : tout ce qui se fait dans le domaine du stagiaire pour la
# deuxième partie de la journée : la racine du site (/srv/site), le raccourci
# « site » et le dossier « tickets » de son dossier personnel.
#
# Ce script ne se lance JAMAIS en root. decouverte-site et decouverte-incidents
# l'appellent sous l'identité du stagiaire (runuser) : root n'écrit rien, ne
# change aucun droit et ne lit rien dans des dossiers qui appartiennent au
# stagiaire, et ne peut donc pas suivre un lien qu'il y aurait posé.
# Rien n'est effacé ici, sauf des liens et les fichiers que le provisioning
# pose lui-même (fiche, tickets) : ce qui gêne est mis de côté sous un autre nom.
#
#   installer [EMPREINTE]   pose ce qui manque (page de départ, fiche, raccourci)
#   reparer [EMPREINTE]     rend en plus la page et les dossiers servables
#   ticket N                dépose le ticket de l'incident N dans le dossier tickets
#   page-sans-droits        incident 2 : retire tous les droits de la page
#
# Pour « installer » et « reparer », le texte de la page de départ est lu sur
# l'entrée standard : decouverte-site (root) le compose, à partir du modèle et
# du prénom. EMPREINTE est le sha256 de la dernière page de départ posée : une
# page qui a encore cette empreinte n'a jamais été modifiée par le stagiaire,
# et suit donc un changement de prénom. Toute autre page est à lui : elle
# n'est jamais remplacée. Les lignes « FAIT page de départ ... » disent à
# decouverte-site que le texte reçu vient d'être posé.
#
# Chaque changement est annoncé par une ligne « FAIT ... » sur la sortie.
set -Eeuo pipefail
umask 022

MODELES=/usr/local/share/decouverte/site
TICKETS=/usr/local/share/decouverte/tickets
RACINE_SITE=/srv/site
COMPTE=stagiaire
if [[ -r /etc/decouverte/decouverte.conf ]]; then
    # shellcheck source=/dev/null
    . /etc/decouverte/decouverte.conf
fi
MAISON=""
# Texte de la page de départ reçu de decouverte-site, son empreinte, et
# l'empreinte de la dernière page de départ posée.
TEXTE_DE_DEPART=""
EMPREINTE_DU_TEXTE=""
EMPREINTE_POSEE=""

fait() { printf 'FAIT %s\n' "$*"; }

# mettre_de_cote CHEMIN : renomme CHEMIN en CHEMIN.ancien.N sans rien effacer,
# et affiche le nouveau nom (sans son dossier).
mettre_de_cote() {
    local n=0
    while [[ -e $1.ancien.$n || -L $1.ancien.$n ]]; do
        n=$((n + 1))
    done
    mv -- "$1" "$1.ancien.$n"
    basename -- "$1.ancien.$n"
}

# faire_place CHEMIN : libère un nom pour un fichier que le provisioning pose
# lui-même. Un lien ou un fichier ordinaire est retiré, le reste mis de côté.
faire_place() {
    if [[ -L $1 || -f $1 ]]; then
        rm -f -- "$1"
    elif [[ -e $1 ]]; then
        mettre_de_cote "$1" >/dev/null
    fi
}

# Le stagiaire est propriétaire de la racine du site : il peut toujours s'en
# rendre les droits, même s'il se les est retirés.
entrer_dans_le_site() {
    if [[ -L $RACINE_SITE || ! -d $RACINE_SITE || ! -O $RACINE_SITE ]]; then
        echo "$RACINE_SITE n'est pas un dossier du compte $COMPTE." >&2
        exit 1
    fi
    if [[ $1 == reparer && $(stat -c %a -- "$RACINE_SITE") != 755 ]]; then
        chmod 0755 -- "$RACINE_SITE"
        fait "droits du dossier $RACINE_SITE remis (755) : le serveur web y entre"
    else
        chmod u+rwx -- "$RACINE_SITE"
    fi
    cd -- "$RACINE_SITE"
}

# Lit sur l'entrée standard le texte de la page de départ composé par
# decouverte-site, et retient l'empreinte de la dernière page posée.
recevoir_la_page_de_depart() {
    if [[ -t 0 ]]; then
        usage
    fi
    TEXTE_DE_DEPART=$(cat)
    if [[ -z $TEXTE_DE_DEPART ]]; then
        echo "Texte de la page de départ attendu sur l'entrée standard." >&2
        exit 1
    fi
    EMPREINTE_DU_TEXTE=$(printf '%s\n' "$TEXTE_DE_DEPART" | sha256sum | cut -d' ' -f1)
    EMPREINTE_POSEE="${1:-}"
}

# Vrai si la page est encore, à l'octet près, la dernière page de départ
# posée : le stagiaire ne l'a jamais modifiée. Seul un petit
# fichier ordinaire du stagiaire, qu'il peut lire et écrire, est examiné, et
# jamais plus de 4 Kio n'en sont lus.
page_jamais_modifiee() {
    local page="$1" taille empreinte
    [[ $EMPREINTE_POSEE =~ ^[0-9a-f]{64}$ ]] || return 1
    [[ -f $page && ! -L $page && -O $page && -r $page && -w $page ]] || return 1
    taille=$(stat -c %s -- "$page" 2>/dev/null) || return 1
    if [[ ! $taille =~ ^[0-9]+$ ]] || ((taille > 4096)); then
        return 1
    fi
    empreinte=$(head -c 4097 -- "$page" 2>/dev/null | sha256sum | cut -d' ' -f1) || return 1
    [[ $empreinte == "$EMPREINTE_POSEE" ]]
}

# La page d'accueil du site, dans le dossier courant.
# À l'installation, elle est posée si rien ne porte son nom. Une page que le
# stagiaire n'a jamais modifiée suit un changement de prénom. Toute autre page
# reste telle quelle : le stagiaire a pu la modifier, un incident a pu lui
# retirer ses droits.
# À la réparation, elle redevient en plus un fichier du stagiaire que le serveur
# web peut lire, en gardant son contenu chaque fois que c'est possible.
page_d_accueil() {
    local page=index.html nom
    if [[ $1 == reparer ]]; then
        if [[ -L $page ]]; then
            rm -f -- "$page"
            fait "index.html était un lien : retiré"
        elif [[ -e $page && ! -f $page ]]; then
            nom=$(mettre_de_cote "$page")
            fait "index.html n'était pas un fichier : gardé ($nom)"
        elif [[ -f $page && ! -O $page ]]; then
            # Fichier d'un autre compte (créé avec sudo, par exemple) : le
            # stagiaire ne peut pas en changer les droits. S'il peut le lire, il
            # en fait sa propre copie ; sinon le fichier est mis de côté.
            if [[ -r $page ]] && cp -- "$page" ".index.html.copie.$$" 2>/dev/null; then
                mv -f -- ".index.html.copie.$$" "$page"
                fait "index.html, créé par un autre compte : rendu au stagiaire, contenu gardé"
            else
                rm -f -- ".index.html.copie.$$"
                nom=$(mettre_de_cote "$page")
                fait "index.html illisible, à un autre compte : gardé ($nom)"
            fi
        fi
    fi
    if [[ ! -e $page && ! -L $page ]]; then
        # Le texte est déjà prêt avant d'ouvrir le fichier : en cas d'échec, il
        # ne reste pas une page vide que l'on prendrait pour celle du stagiaire.
        printf '%s\n' "$TEXTE_DE_DEPART" >"$page"
        chmod 0644 -- "$page"
        fait "page de départ posée : index.html manquait"
    elif [[ $EMPREINTE_POSEE != "$EMPREINTE_DU_TEXTE" ]] && page_jamais_modifiee "$page"; then
        # Le prénom a changé depuis que la page a été posée, et elle est
        # restée celle du provisioning : elle prend le nouveau prénom. Ses
        # droits ne sont pas touchés.
        printf '%s\n' "$TEXTE_DE_DEPART" >"$page"
        fait "page de départ, jamais modifiée, reposée au nouveau prénom"
    fi
    if [[ $1 == reparer && $(stat -c %a -- "$page") != 644 ]]; then
        chmod 0644 -- "$page"
        fait "droits de index.html remis (644) : le serveur web peut la lire"
    fi
}

# La fiche est celle du provisioning : tout ce qui n'est pas ce fichier-là, à
# l'identique, est remplacé.
fiche() {
    local nom=LISEZ-MOI.txt
    if [[ -f $nom && ! -L $nom ]] && cmp -s -- "$MODELES/$nom" "$nom"; then
        return 0
    fi
    faire_place "$nom"
    cp -- "$MODELES/$nom" "$nom"
    chmod 0644 -- "$nom"
    fait "fiche $nom posée dans $RACINE_SITE"
}

# Le raccourci « site » du dossier personnel, vers la racine du site.
raccourci() {
    local lien="$MAISON/site" nom
    if [[ -L $lien && $(readlink -- "$lien") == "$RACINE_SITE" ]]; then
        return 0
    fi
    if [[ -L $lien ]]; then
        rm -f -- "$lien"
    elif [[ -e $lien ]]; then
        nom=$(mettre_de_cote "$lien")
        fait "« site » n'était plus le raccourci : gardé ($nom)"
    fi
    ln -s -- "$RACINE_SITE" "$lien"
    fait "raccourci site posé dans le dossier personnel, vers $RACINE_SITE"
}

# Le dossier « tickets » du dossier personnel : un vrai dossier du stagiaire.
# Avec « creer », il est créé s'il manque ; sinon il n'est refait que si
# quelque chose d'autre porte son nom.
dossier_des_tickets() {
    local dossier="$MAISON/tickets" nom refaire="${1:-}"
    if [[ -L $dossier ]]; then
        rm -f -- "$dossier"
        refaire=creer
        fait "« tickets » était un lien : retiré"
    elif [[ -e $dossier && (! -d $dossier || ! -O $dossier) ]]; then
        nom=$(mettre_de_cote "$dossier")
        refaire=creer
        fait "« tickets » n'était plus un vrai dossier : gardé ($nom)"
    fi
    if [[ -d $dossier ]]; then
        chmod u+rwx -- "$dossier"
    elif [[ $refaire == creer ]]; then
        mkdir -- "$dossier"
        fait "dossier tickets créé dans le dossier personnel"
    fi
}

deposer_ticket() {
    local modele="$TICKETS/ticket-$1.txt" cible="$MAISON/tickets/ticket-$1.txt"
    if [[ ! -r $modele ]]; then
        echo "Ticket $1 introuvable dans $TICKETS." >&2
        exit 1
    fi
    dossier_des_tickets creer
    faire_place "$cible"
    cp -- "$modele" "$cible"
    chmod 0644 -- "$cible"
    fait "ticket déposé : $cible"
}

# Incident 2 : la page perd tous ses droits. Le stagiaire en reste
# propriétaire : il peut les lui rendre avec chmod, sans sudo.
page_sans_droits() {
    local page="$RACINE_SITE/index.html"
    if [[ -L $page || ! -f $page || ! -O $page ]]; then
        echo "$page n'est pas un fichier ordinaire du compte $COMPTE." >&2
        exit 1
    fi
    chmod 000 -- "$page"
    fait "droits de index.html retirés (000)"
}

usage() {
    echo "Usage : site-stagiaire.sh installer | reparer | ticket N | page-sans-droits" >&2
    echo "        (lancé par decouverte-site et decouverte-incidents, au nom du stagiaire ;" >&2
    echo "        installer et reparer lisent le texte de la page de départ sur l'entrée)" >&2
    exit 2
}

principal() {
    if ((EUID == 0)) || [[ $(id -un) != "$COMPTE" ]]; then
        echo "Ce script se lance sous l'identité du compte $COMPTE, jamais en root." >&2
        exit 2
    fi
    MAISON=$(getent passwd "$COMPTE" | cut -d: -f6) || MAISON=""
    if [[ -z $MAISON || -L $MAISON || ! -d $MAISON || ! -O $MAISON ]]; then
        echo "Dossier personnel du compte $COMPTE introuvable." >&2
        exit 1
    fi
    # Propriétaire de son dossier personnel, il peut toujours s'en rendre les droits.
    chmod u+rwx -- "$MAISON"
    case "${1:-}" in
        installer | reparer)
            recevoir_la_page_de_depart "${2:-}"
            entrer_dans_le_site "$1"
            page_d_accueil "$1"
            fiche
            raccourci
            if [[ $1 == reparer ]]; then
                dossier_des_tickets
            fi
            ;;
        ticket)
            [[ ${2:-} =~ ^[0-9]$ ]] || usage
            deposer_ticket "$2"
            ;;
        page-sans-droits)
            page_sans_droits
            ;;
        *)
            usage
            ;;
    esac
}

principal "$@"
