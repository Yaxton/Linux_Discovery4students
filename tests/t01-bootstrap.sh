# T1 et T2 : bootstrap en ligne, puis second passage. Fichier sourcé par run-all.sh.
# Les durées mesurées ici sont lues par run-all.sh.
# shellcheck shell=bash disable=SC2034

DUREE_T1=0
DUREE_T2=0

# Empreinte de tout ce qui ne doit pas bouger entre deux passages.
# Rend une ligne vide si rien n'a pu être relevé : une comparaison de deux
# relevés vides ne doit pas passer pour une réussite.
empreinte_etat() {
    # shellcheck disable=SC2016
    cible 'set -o pipefail; n=$(sudo find /var/lib/decouverte -type f | wc -l); [ "$n" -gt 0 ] && sudo find /var/lib/decouverte -type f -print0 | sudo sort -z | sudo xargs -0 -r sha256sum | sha256sum' 2>/dev/null || true
}

t1_bootstrap() {
    local code=0
    titre "T1 : bootstrap en ligne sur cible propre"
    lancer_bootstrap T1 "" --prenom "$PRENOM_TEST" || code=$?
    DUREE_T1=$DUREE
    if ((code == 0)) && grep -q "^BILAN : OK" "$SORTIES/T1.txt"; then
        resultat T1 OK "code de retour 0, bilan vert, durée $((DUREE / 60)) min $((DUREE % 60)) s"
    else
        resultat T1 KO "code de retour $code (voir T1.txt)"
        return 1
    fi
    # Le commit installé sur la cible est bien celui que le cycle a figé.
    if grep -qF "Commit : ${COMMIT_TEST:0:7}" "$SORTIES/T1.txt"; then
        resultat T1 OK "le commit installé sur la cible est celui servi par le cycle"
    else
        resultat T1 KO "le commit affiché au bilan n'est pas celui servi par le cycle (${COMMIT_TEST:0:7})"
    fi
    if ((DUREE <= 300)); then
        resultat T1 OK "objectif de durée tenu : ${DUREE} s pour 300 s au plus"
    else
        resultat T1 KO "objectif de durée dépassé : ${DUREE} s pour 300 s au plus"
    fi
}

t2_second_passage() {
    local code=0 avant apres
    titre "T2 : second bootstrap, rien ne doit changer"
    avant=$(empreinte_etat)
    lancer_bootstrap T2 "" --prenom "$PRENOM_TEST" || code=$?
    DUREE_T2=$DUREE
    apres=$(empreinte_etat)
    if ((code == 0)) && grep -q "^BILAN : OK" "$SORTIES/T2.txt"; then
        resultat T2 OK "code de retour 0, bilan vert, durée ${DUREE} s"
    else
        resultat T2 KO "code de retour $code (voir T2.txt)"
    fi
    if grep -qE '^Ansible : .*changed=0 ' "$SORTIES/T2.txt"; then
        resultat T2 OK "Ansible n'a rien modifié (changed=0)"
    else
        resultat T2 KO "Ansible a modifié quelque chose : $(grep '^Ansible : ' "$SORTIES/T2.txt" || echo 'récapitulatif absent')"
    fi
    if [[ -n $avant && $avant == "$apres" ]]; then
        resultat T2 OK "codes et progression inchangés (même empreinte de /var/lib/decouverte)"
    else
        resultat T2 KO "le contenu de /var/lib/decouverte a changé entre les deux passages"
    fi
}
