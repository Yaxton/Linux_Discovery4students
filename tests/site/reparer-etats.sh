#!/usr/bin/env bash
# reparer-etats.sh : « sudo decouverte-admin reparer » depuis des états abîmés.
#
# À lancer sur la cible, depuis le compte du tuteur du lab (sudo sans mot de
# passe), une fois le stagiaire promu, son site en état et un ticket déjà reçu.
# Pour chaque état : le stagiaire (ou l'encadrant) abîme le site, l'encadrant
# répare, puis l'état obtenu est contrôlé. Une ligne « OK » ou « KO » par
# contrôle. L'empreinte de ce qui appartient à root est relevée avant et après :
# aucune réparation ne doit y toucher, même quand le stagiaire a remplacé un de
# ses dossiers par un lien vers un dossier de root.
#
# Usage : reparer-etats.sh PRENOM   (le prénom attendu dans la page de départ)
set -uo pipefail

PRENOM="${1:?prénom attendu}"
PAGE=/srv/site/index.html
MAISON=/home/stagiaire
NOMINAL="active enabled, code 200, page fichier stagiaire 644, raccourci /srv/site, tickets dossier stagiaire"
NB_OK=0
NB_KO=0

# Commande dans une session du stagiaire (sans apostrophe dans la commande).
stagiaire() { sudo su - stagiaire -c "$1"; }

code_http() { curl -s -o /dev/null --max-time 5 -w '%{http_code}' http://localhost/ || true; }

nature() {
    if sudo test -L "$1"; then
        echo lien
    elif sudo test -f "$1"; then
        echo fichier
    elif sudo test -d "$1"; then
        echo dossier
    elif sudo test -e "$1"; then
        echo autre
    else
        echo absent
    fi
}

# L'état du site en une ligne, à comparer à NOMINAL.
etat_du_site() {
    printf '%s %s, code %s, page %s %s, raccourci %s, tickets %s %s\n' \
        "$(systemctl is-active nginx)" "$(systemctl is-enabled nginx 2>/dev/null)" "$(code_http)" \
        "$(nature "$PAGE")" "$(sudo stat -c '%U %a' "$PAGE" 2>/dev/null)" \
        "$(sudo readlink "$MAISON/site" 2>/dev/null)" \
        "$(nature "$MAISON/tickets")" "$(sudo stat -c '%U' "$MAISON/tickets" 2>/dev/null)"
}

# Empreinte de ce qui appartient à root et qu'une réparation ne doit pas changer.
etat_de_root() {
    {
        sudo stat -c '%U:%G %a %n' /etc/shadow /etc/sudoers.d /etc/sudoers.d/decouverte /srv /srv/coffre \
            /srv/coffre/code-secret.txt /var/lib/decouverte/secrets /var/lib/decouverte/secrets/codes \
            /etc/nginx /usr/local/share/decouverte/site /usr/local/share/decouverte/tickets
        sudo sha256sum /etc/shadow /etc/sudoers.d/decouverte /srv/coffre/code-secret.txt /var/lib/decouverte/secrets/codes
        sudo find /etc/nginx /usr/local/share/decouverte /usr/local/lib/decouverte /etc/decouverte -type f -exec sha256sum {} + | sort
        sudo ls -lA --time-style=+%s /etc/sudoers.d /srv/coffre /etc/nginx/sites-enabled
        sudo ls -A /srv
    } 2>&1 | sha256sum | cut -c1-16
}

reparer() {
    sudo decouverte-admin reparer
    echo "reparer : code $?"
}

# verdict LIBELLÉ OBTENU ATTENDU
verdict() {
    if [[ $2 == "$3" ]]; then
        echo "OK  $1"
        NB_OK=$((NB_OK + 1))
    else
        echo "KO  $1 : obtenu « $2 », attendu « $3 »"
        NB_KO=$((NB_KO + 1))
    fi
}

# Restes d'un passage précédent de ce script.
stagiaire "chmod u+rwx /srv/site; rm -rf site.ancien.* tickets.ancien.* /srv/site/*.ancien.*" 2>/dev/null
echo "état de départ : $(etat_du_site)"
echo "root avant : $(etat_de_root)"

echo
echo "=== 1. Serveur arrêté et désactivé"
sudo systemctl disable --now nginx >/dev/null 2>&1
echo "abîmé : $(etat_du_site)"
reparer
verdict "serveur arrêté et désactivé : de nouveau démarré et activé" "$(etat_du_site)" "$NOMINAL"

echo
echo "=== 2. Page sans aucun droit (000)"
contenu_avant=$(stagiaire "sha256sum $PAGE")
stagiaire "chmod 000 $PAGE"
echo "abîmé : $(etat_du_site)"
reparer
verdict "page en 000 : de nouveau lisible" "$(etat_du_site)" "$NOMINAL"
verdict "page en 000 : son contenu est gardé" "$(stagiaire "sha256sum $PAGE")" "$contenu_avant"

echo
echo "=== 3. Page effacée"
stagiaire "rm -f $PAGE"
echo "abîmé : $(etat_du_site)"
reparer
verdict "page effacée : le site répond de nouveau" "$(etat_du_site)" "$NOMINAL"
verdict "page effacée : la page de départ est reposée, au prénom du stagiaire" \
    "$(stagiaire "grep -c \"<h1>$PRENOM vous souhaite la bienvenue !</h1>\" $PAGE")" "1"

echo
echo "=== 4. Raccourci « site » remplacé par un fichier"
stagiaire "rm -f site && echo brouillon-du-stagiaire >site"
echo "abîmé : $(etat_du_site) ; site : $(nature "$MAISON/site")"
reparer
verdict "raccourci remplacé par un fichier : le raccourci est reposé" "$(etat_du_site)" "$NOMINAL"
verdict "raccourci remplacé par un fichier : le fichier est gardé sous un autre nom" \
    "$(stagiaire "cat site.ancien.0")" "brouillon-du-stagiaire"

echo
echo "=== 5. Dossier tickets remplacé par un lien vers un dossier de root"
stagiaire "rm -rf tickets && ln -s /etc/sudoers.d tickets"
echo "abîmé : $(etat_du_site)"
reparer
verdict "tickets remplacé par un lien vers /etc/sudoers.d : de nouveau un dossier du stagiaire" "$(etat_du_site)" "$NOMINAL"

echo
echo "=== 6. Le même lien, puis un incident : le ticket ne part pas chez root"
stagiaire "rm -rf tickets && ln -s /etc/sudoers.d tickets"
sudo decouverte-admin incident 1
echo "incident 1 : code $?"
verdict "incident lancé avec ce lien : le ticket est dans un vrai dossier du stagiaire, rien chez root" \
    "$(nature "$MAISON/tickets") $(nature "$MAISON/tickets/ticket-1.txt") $(sudo find /etc/sudoers.d -name 'ticket*' | wc -l)" "dossier fichier 0"
reparer
verdict "après cet incident : site remis en état" "$(etat_du_site)" "$NOMINAL"

echo
echo "=== 7. Page créée avec sudo : elle appartient à root"
sudo rm -f "$PAGE"
echo "<h1>Page faite avec sudo</h1>" | sudo tee "$PAGE" >/dev/null
echo "abîmé : $(etat_du_site)"
reparer
verdict "page créée avec sudo : elle redevient un fichier du stagiaire" "$(etat_du_site)" "$NOMINAL"
verdict "page créée avec sudo : son contenu est gardé" "$(stagiaire "cat $PAGE")" "<h1>Page faite avec sudo</h1>"

echo
echo "=== 8. nginx lancé à la main, hors de son service"
# Service arrêté, le stagiaire tape « sudo nginx » au lieu de la commande de sa
# fiche : le site répond, mais le service ne peut plus démarrer (le port 80 est
# pris), et l'arrêter n'arrêterait rien. « sudo systemctl start nginx », la
# commande de la fiche et du ticket 1, échoue alors.
sudo systemctl stop nginx
sudo nginx
echo "abîmé : $(etat_du_site) ; nginx de root : $(pgrep -u root -x nginx | wc -l)"
sudo systemctl start nginx 2>&1 | head -n 2 | sed 's/^/    /'
echo "sudo systemctl start nginx : code ${PIPESTATUS[0]} ; service $(systemctl is-active nginx)"
sortie=$(sudo decouverte-admin incident 1 2>&1)
code=$?
# En retrait : une ligne de cette sortie commence par « KO », et c'est voulu.
printf '    %s\n' "${sortie//$'\n'/$'\n'    }"
echo "incident 1 : code $code"
verdict "nginx hors de son service : un incident est refusé, et renvoie à reparer" \
    "$code $(grep -c '^KO  Incident 1 non lancé' <<<"$sortie") $(grep -c 'sudo decouverte-admin reparer' <<<"$sortie") $(code_http)" "1 1 1 200"
reparer
verdict "nginx hors de son service : il est arrêté, puis le service démarre et sert le site" "$(etat_du_site)" "$NOMINAL"
verdict "nginx hors de son service : il ne reste que le nginx du service" \
    "$(pgrep -u root -x nginx | paste -sd' ')" "$(systemctl show -p MainPID --value nginx)"

echo
echo "=== 9. Tout à la fois, avec des pièges"
# Serveur arrêté et désactivé ; page remplacée par un lien vers /etc/shadow ;
# fiche remplacée par un dossier ; raccourci remplacé par un dossier plein ;
# tickets remplacé par un lien vers le coffre de root ; racine du site en 000.
sudo systemctl disable --now nginx >/dev/null 2>&1
stagiaire "cd /srv/site && rm -f index.html LISEZ-MOI.txt && ln -s /etc/shadow index.html && mkdir LISEZ-MOI.txt && cd && rm -rf site tickets && mkdir -p site/dedans && ln -s /srv/coffre tickets && chmod 000 /srv/site"
echo "abîmé : $(etat_du_site) ; racine : $(sudo stat -c '%U %a' /srv/site)"
verdict "tout à la fois : decouverte-admin verifier ne signale aucun KO (rien de cela n'est garanti par le provisioning)" \
    "$(sudo decouverte-admin verifier | tail -n 1 | sed 's/.*, //')" "0 KO"
reparer
verdict "tout à la fois : site remis en état" "$(etat_du_site)" "$NOMINAL"
verdict "tout à la fois : fiche reposée, page de départ reposée, dossier du stagiaire gardé à part" \
    "$(stagiaire "cmp -s /usr/local/share/decouverte/site/LISEZ-MOI.txt site/LISEZ-MOI.txt && echo fiche; grep -c \"<h1>$PRENOM vous souhaite\" $PAGE; test -d site.ancien.1/dedans && echo dossier" | paste -sd' ')" \
    "fiche 1 dossier"

echo
echo "=== 10. Rien d'abîmé"
sortie=$(reparer)
printf '%s\n' "$sortie"
verdict "rien d'abîmé : reparer le dit et ne change rien" \
    "$(grep -c '^OK  Rien à réparer' <<<"$sortie") $(etat_du_site)" "1 $NOMINAL"

echo
echo "root après : $(etat_de_root)"
echo "BILAN des états abîmés : $NB_OK OK, $NB_KO KO"
