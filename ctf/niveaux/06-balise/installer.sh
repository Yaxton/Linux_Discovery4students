#!/usr/bin/env bash
# Niveau 6, Balise : un service arrêté par défaut, qui publie le code tant qu'il tourne.
# Ni l'unité ni le script ne contiennent le code : il est lu chez root au démarrage.
set -Eeuo pipefail

install -d -m 0755 -o root -g root /usr/local/lib/decouverte
cat >/usr/local/lib/decouverte/balise <<'SCRIPT'
#!/usr/bin/env bash
# Service « balise » de la mission 6.
set -Eeuo pipefail
umask 022
case "${1:-}" in
    publier)
        printf 'Balise allumée. Le code de la mission 6 est : %s\n' "$(/usr/local/sbin/decouverte-ctf code 6)" >/run/balise/code.txt
        ;;
    veiller)
        while :; do
            sleep 3600
        done
        ;;
esac
SCRIPT
chown root:root /usr/local/lib/decouverte/balise
chmod 0700 /usr/local/lib/decouverte/balise

cat >/etc/systemd/system/balise.service <<'UNITE'
[Unit]
Description=Balise de l'ancien administrateur (mission 6)

[Service]
Type=simple
RuntimeDirectory=balise
RuntimeDirectoryMode=0755
ExecStartPre=/usr/local/lib/decouverte/balise publier
ExecStart=/usr/local/lib/decouverte/balise veiller
UNITE
chmod 0644 /etc/systemd/system/balise.service

systemctl daemon-reload
systemctl stop balise.service
