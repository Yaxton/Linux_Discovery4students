# TL : le bootstrap sur un réseau lent, celui d'un téléphone en partage de
# connexion dans une zone mal couverte. Fichier sourcé par run-all.sh.
# Hors du cycle, à lancer seul : TESTS=TL tests/run-all.sh
# shellcheck shell=bash

# Bridage posé sur la cible elle-même : réception limitée, délai et pertes à
# l'émission. Le SSH du banc passe par la même carte : il est bridé lui aussi.
TL_DEBIT=2mbit
TL_DELAI=200ms
TL_PERTES=1%

tl_brider() {
    {
        printf 'debit=%q delai=%q pertes=%q\n' "$TL_DEBIT" "$TL_DELAI" "$TL_PERTES"
        cat <<'EOF'
carte=$(ip -o route get 1.1.1.1 | sed -n 's/.* dev \([^ ]*\).*/\1/p')
sudo tc qdisc add dev "$carte" root netem delay "$delai" loss "$pertes"
sudo tc qdisc add dev "$carte" handle ffff: ingress
sudo tc filter add dev "$carte" parent ffff: protocol all u32 match u32 0 0 police rate "$debit" burst 64k drop
tc qdisc show dev "$carte" | grep -c -E 'netem|ingress'
EOF
    } | cible_script
}

tl_debrider() {
    cible_script <<'EOF' || true
carte=$(ip -o route get 1.1.1.1 | sed -n 's/.* dev \([^ ]*\).*/\1/p')
sudo tc qdisc del dev "$carte" root 2>/dev/null
sudo tc qdisc del dev "$carte" ingress 2>/dev/null
EOF
}

tl_reseau_lent() {
    local code=0 adresse etiquette attendu installe poses mesure
    titre "TL : bootstrap sur un réseau lent ($TL_DEBIT en réception, $TL_DELAI de délai, $TL_PERTES de pertes)"
    adresse=$(depot_public)
    etiquette=$(git ls-remote --tags --refs --sort=-v:refname "$adresse" 'v*' | sed -n '1s|.*refs/tags/||p' || true)
    if [[ -z $adresse || -z $etiquette ]]; then
        resultat TL KO "dépôt public injoignable ou sans étiquette publiée (adresse « $adresse »)"
        return 0
    fi
    attendu=$(commit_publie "$adresse" "$etiquette")
    poses=$(tl_brider 2>&1 | tail -n 1 || true)
    if [[ $poses != 2 ]]; then
        resultat TL KO "le bridage du réseau n'a pas pu être posé sur la cible (« $poses »)"
        tl_debrider
        return 0
    fi
    # La preuve du bridage : un fichier de 4 Mo du miroir, chronométré sur la cible.
    # shellcheck disable=SC2016
    mesure=$(cible 'debut=$(date +%s); wget -q -O /dev/null --timeout=30 --tries=1 http://archive.ubuntu.com/ubuntu/dists/resolute/Contents-amd64.gz --header="Range: bytes=0-3999999"; echo "$(( $(date +%s) - debut ))"' || true)
    lancer_bootstrap TL-reseau-lent "DECOUVERTE_REPO_URL=$adresse DECOUVERTE_REF=$etiquette" --prenom "$PRENOM_TEST" || code=$?
    tl_debrider
    installe=$(commit_installe "$SORTIES/TL-reseau-lent.txt")
    if [[ $mesure =~ ^[0-9]+$ ]] && ((mesure >= 10)); then
        resultat TL OK "réseau bridé sur la cible : 4 Mo du miroir téléchargés en $mesure s (moins de 2 s sans bridage)"
    else
        resultat TL KO "le bridage n'est pas prouvé : 4 Mo du miroir téléchargés en « $mesure » s"
    fi
    if ((code == 0)) && grep -q "^BILAN : OK" "$SORTIES/TL-reseau-lent.txt" && [[ -n $installe && $attendu == "$installe"* ]]; then
        resultat TL OK "bootstrap complet sur ce réseau lent, dépôt public en https (étiquette $etiquette) : bilan vert en $((DUREE / 60)) min $((DUREE % 60)) s"
    else
        resultat TL KO "bootstrap sur réseau lent : code $code en ${DUREE} s, commit installé « $installe » (voir TL-reseau-lent.txt)"
    fi
}
