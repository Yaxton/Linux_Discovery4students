#!/usr/bin/env bash
# Niveau 8, Vitrine : une page servie par un petit serveur HTTP local. Les
# fichiers de la page sont illisibles pour le stagiaire : seul le service les lit.
set -Eeuo pipefail

if ! id vitrine >/dev/null 2>&1; then
    useradd --system --no-create-home --home-dir /nonexistent --shell /usr/sbin/nologin vitrine
fi

install -d -m 0750 -o root -g vitrine /srv/vitrine
cat >/srv/vitrine/index.html <<PAGE
<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<title>La vitrine</title>
</head>
<body>
<h1>La vitrine de l'ancien administrateur</h1>
<p>Bravo : tu sais lire une page web depuis le terminal.</p>
<p>Le code de la mission 8 est : $CODE</p>
</body>
</html>
PAGE
chown root:vitrine /srv/vitrine/index.html
chmod 0640 /srv/vitrine/index.html

cat >/etc/systemd/system/vitrine.service <<'UNITE'
[Unit]
Description=Vitrine web locale (mission 8)
After=network.target

[Service]
Type=simple
User=vitrine
Group=vitrine
ExecStart=/usr/bin/python3 -u -m http.server 8080 --bind 127.0.0.1 --directory /srv/vitrine
Restart=on-failure
RestartSec=5

[Install]
WantedBy=multi-user.target
UNITE
chmod 0644 /etc/systemd/system/vitrine.service

systemctl daemon-reload
systemctl enable vitrine.service >/dev/null 2>&1
systemctl restart vitrine.service
# Le service met un instant à ouvrir son port.
for _ in $(seq 1 30); do
    if curl -s --noproxy '*' -o /dev/null http://127.0.0.1:8080/; then
        exit 0
    fi
    sleep 0.5
done
echo "Le service vitrine ne répond pas sur le port 8080." >&2
exit 1
