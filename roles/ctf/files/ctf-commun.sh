# Fonctions communes des commandes du CTF : mission, indice, valider, progression.
# Fichier sourcé. Tout ce qui est lu ici est public : aucun code en clair.
# shellcheck shell=bash

CTF_PARTAGE=/usr/local/share/decouverte
CTF_NIVEAUX="$CTF_PARTAGE/niveaux"
CTF_ETAT=/var/lib/decouverte/etat
CTF_EMPREINTES=/var/lib/decouverte/empreintes
PRENOM=""
if [[ -r /etc/decouverte/decouverte.conf ]]; then
    # shellcheck source=/dev/null
    . /etc/decouverte/decouverte.conf
fi

GRAS=""
VERT=""
JAUNE=""
NORMAL=""
if [[ -t 1 ]]; then
    GRAS=$'\e[1m'
    VERT=$'\e[32m'
    JAUNE=$'\e[33m'
    NORMAL=$'\e[0m'
fi

# Numéros des niveaux installés, un par ligne, dans l'ordre.
ctf_numeros() {
    local dossier nom
    for dossier in "$CTF_NIVEAUX"/[0-9][0-9]-*/; do
        [[ -d $dossier ]] || continue
        nom=$(basename "$dossier")
        printf '%d\n' "$((10#${nom%%-*}))"
    done
}

ctf_dernier() {
    ctf_numeros | tail -n 1
}

# ctf_dossier N : dossier public du niveau N.
ctf_dossier() {
    local dossier
    for dossier in "$CTF_NIVEAUX"/"$(printf '%02d' "$1")"-*/; do
        if [[ -d $dossier ]]; then
            printf '%s\n' "${dossier%/}"
            return 0
        fi
    done
    return 1
}

# ctf_nom N : nom du niveau N.
ctf_nom() {
    local dossier
    dossier=$(ctf_dossier "$1") || return 1
    # shellcheck source=/dev/null
    (. "$dossier/niveau.conf" && printf '%s' "${NOM:-}")
}

# Lit un compteur de l'état (niveau en cours, indices déjà vus). 0 par défaut.
ctf_lire() {
    local valeur=0
    # Un fichier ordinaire seulement : un tube nommé bloquerait la lecture.
    if [[ -f $CTF_ETAT/$1 && ! -L $CTF_ETAT/$1 && -r $CTF_ETAT/$1 ]]; then
        read -r -n 8 valeur <"$CTF_ETAT/$1" || true
    fi
    [[ $valeur =~ ^[0-9]{1,3}$ ]] || valeur=0
    printf '%d\n' "$((10#$valeur))"
}

ctf_ecrire() {
    printf '%s\n' "$2" >"$CTF_ETAT/$1"
}

ctf_noter() {
    printf '%s %s\n' "$(date '+%F %T')" "$*" >>"$CTF_ETAT/journal"
}

# Dans le terminal de GameShell, « chez toi » est le monde du jeu, sudo est
# désactivé et ps coupe ses lignes : les missions n'y sont pas faisables. Mieux
# vaut le dire tout de suite que laisser le stagiaire chercher pourquoi.
ctf_refuser_gameshell() {
    if [[ -n ${GSH_ROOT:-} ]]; then
        echo "Tu es encore dans le jeu GameShell : la chasse aux codes n'y marche pas."
        echo "Quitte d'abord le jeu en tapant :   gsh exit"
        echo "Puis tape de nouveau ta commande."
        exit 3
    fi
}

# Refuse d'aller plus loin si la progression n'est pas modifiable par l'appelant.
ctf_exiger_progression() {
    if [[ ! -d $CTF_NIVEAUX || ! -r $CTF_EMPREINTES ]]; then
        echo "Le jeu n'est pas installé sur cette machine. Appelle ton tuteur." >&2
        exit 3
    fi
    # Le propriétaire du dossier seulement : root pourrait y écrire aussi, mais
    # il suivrait alors les liens que le stagiaire y aurait posés.
    if [[ ! -O $CTF_ETAT || ! -w $CTF_ETAT ]]; then
        echo "Cette commande se lance depuis le compte du stagiaire." >&2
        exit 3
    fi
}

# ctf_empreinte SEL NIVEAU CODE
ctf_empreinte() {
    printf '%s:%s:%s' "$1" "$2" "$3" | sha256sum | cut -d' ' -f1
}

# ctf_code_juste NIVEAU CODE : vrai si CODE est le code du niveau.
ctf_code_juste() {
    local numero sel attendue
    while IFS=: read -r numero sel attendue; do
        if [[ $numero == "$1" ]]; then
            [[ $(ctf_empreinte "$sel" "$1" "$2") == "$attendue" ]]
            return
        fi
    done <"$CTF_EMPREINTES"
    return 1
}

ctf_afficher_diplome() {
    local nom="${PRENOM:-toi}"
    printf '%s' "$VERT"
    sed "s/@PRENOM@/$nom/g" "$CTF_PARTAGE/diplome.txt"
    printf '%s' "$NORMAL"
}

# Affiche la mission en cours, ou le diplôme si tout est validé.
ctf_afficher_mission() {
    local niveau dernier dossier
    niveau=$(ctf_lire niveau)
    dernier=$(ctf_dernier)
    if ((niveau > dernier)); then
        ctf_afficher_diplome
        return 0
    fi
    dossier=$(ctf_dossier "$niveau") || {
        echo "Mission $niveau introuvable. Appelle ton tuteur." >&2
        return 3
    }
    if ((niveau == 0)); then
        printf '%s=== Entraînement : %s ===%s\n' "$GRAS" "$(ctf_nom 0)" "$NORMAL"
    else
        printf '%s=== Mission %d sur %d : %s ===%s\n' "$GRAS" "$niveau" "$dernier" "$(ctf_nom "$niveau")" "$NORMAL"
    fi
    cat "$dossier/mission.txt"
    printf '%sUn coup de pouce ? Tape : indice     Tu as le code ? Tape : valider LE-CODE%s\n' "$JAUNE" "$NORMAL"
}
