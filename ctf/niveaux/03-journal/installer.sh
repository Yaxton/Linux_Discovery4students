#!/usr/bin/env bash
# Niveaux 3 et 4, Journal et Comptage : un faux journal de serveur web de 6000
# lignes, avec une seule ligne ALERTE (code du niveau 3) et un nombre précis de
# lignes ERREUR (réponse du niveau 4). Les codes passent par l'environnement.
set -Eeuo pipefail

install -d -m 0755 -o root -g root /var/log/decouverte
NOMBRE_ERREURS=$("$DECOUVERTE_CTF" code 4)
export NOMBRE_ERREURS
JOURNAL=/var/log/decouverte/serveur.log python3 - <<'PYTHON'
import datetime
import os
import random

TOTAL = 6000
code = os.environ["CODE"]
nombre_erreurs = int(os.environ["NOMBRE_ERREURS"])

pages = ["/", "/index.html", "/contact.html", "/photos/chat.jpg", "/photos/plage.jpg",
         "/menu.html", "/horaires.html", "/style.css", "/logo.png", "/actualites.html"]
perdues = ["/admin.php", "/ancien-site.html", "/secret.txt", "/photos/licorne.jpg", "/panier.html"]
avertissements = ["reponse lente (2 secondes)", "disque rempli a 81 pour cent",
                  "trop de visiteurs en meme temps", "memoire presque pleine"]

lignes = ["ERREUR"] * nombre_erreurs + ["ALERTE"]
nombre_avertissements = 150
lignes += ["AVERTISSEMENT"] * nombre_avertissements
lignes += ["INFO"] * (TOTAL - len(lignes))
random.shuffle(lignes)

instant = datetime.datetime(2026, 12, 1, 0, 0, 3)
with open(os.environ["JOURNAL"], "w", encoding="utf-8") as journal:
    for genre in lignes:
        instant += datetime.timedelta(seconds=random.randint(4, 40))
        adresse = f"203.0.113.{random.randint(2, 250)}"
        date = instant.strftime("%Y-%m-%d %H:%M:%S")
        if genre == "INFO":
            texte = f"INFO visite de {adresse} : page {random.choice(pages)} envoyee"
        elif genre == "AVERTISSEMENT":
            texte = f"AVERTISSEMENT {random.choice(avertissements)}"
        elif genre == "ERREUR":
            texte = f"ERREUR visite de {adresse} : page {random.choice(perdues)} introuvable"
        else:
            texte = f"ALERTE connexion de l'ancien administrateur. Il a laisse ce code : {code}"
        journal.write(f"{date} {texte}\n")
PYTHON
chown root:root /var/log/decouverte/serveur.log
chmod 0644 /var/log/decouverte/serveur.log
