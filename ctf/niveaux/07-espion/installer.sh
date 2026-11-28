#!/usr/bin/env bash
# Niveau 7, Espion : un processus lancé au démarrage, dont la ligne de commande
# porte le code. Le code n'est écrit ni dans l'unité ni dans les scripts : le
# lanceur le lit chez root, puis abandonne ses droits.
set -Eeuo pipefail

if ! id espion >/dev/null 2>&1; then
    useradd --system --no-create-home --home-dir /nonexistent --shell /usr/sbin/nologin espion
fi

install -d -m 0755 -o root -g root /usr/local/lib/decouverte
cat >/usr/local/lib/decouverte/espion <<'SCRIPT'
#!/usr/bin/env bash
# Processus « espion » de la mission 7. Il ne fait rien : son secret est dans
# les mots qui ont servi à le lancer.
while :; do
    sleep 3600
done
SCRIPT
chown root:root /usr/local/lib/decouverte/espion
chmod 0755 /usr/local/lib/decouverte/espion

cat >/usr/local/lib/decouverte/espion-lanceur <<'SCRIPT'
#!/usr/bin/env bash
set -Eeuo pipefail
code=$(/usr/local/sbin/decouverte-ctf code 7)
exec setpriv --reuid=espion --regid=espion --clear-groups \
    /usr/local/lib/decouverte/espion "--code-secret=$code"
SCRIPT
chown root:root /usr/local/lib/decouverte/espion-lanceur
chmod 0700 /usr/local/lib/decouverte/espion-lanceur

cat >/etc/systemd/system/espion.service <<'UNITE'
[Unit]
Description=Processus espion (mission 7)

[Service]
Type=simple
ExecStart=/usr/local/lib/decouverte/espion-lanceur
Restart=on-failure
RestartSec=5

[Install]
WantedBy=multi-user.target
UNITE
chmod 0644 /etc/systemd/system/espion.service

systemctl daemon-reload
systemctl enable espion.service >/dev/null 2>&1
systemctl restart espion.service
