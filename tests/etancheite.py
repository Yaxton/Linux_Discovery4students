#!/usr/bin/env python3
"""Cherche des codes en clair dans tout ce que l'utilisateur courant peut lire.

À lancer sur la cible, depuis le compte stagiaire. L'entrée standard donne une
ligne « NIVEAU CODE » par code à chercher. La sortie donne une ligne par
endroit où un code a été trouvé, sans jamais afficher le code :

    NIVEAU fichier:/chemin/du/fichier
    NIVEAU processus:ligne de commande (nom du programme)
    NIVEAU environnement:PID (nom du programme)
    NIVEAU journal:journal système
    NIVEAU sortie:commande dont la sortie contient le code

La dernière ligne est « FIN » : elle prouve que la recherche est allée au bout.
"""
import os
import subprocess
import sys

EXCLUS = {"proc", "sys", "dev"}
COMMANDES = [
    ["sudo", "-n", "-l"],
    ["systemctl", "show", "espion.service", "balise.service", "vitrine.service"],
    ["systemctl", "cat", "espion.service", "balise.service", "vitrine.service"],
    ["crontab", "-l"],
]


def lire_codes():
    codes = {}
    for ligne in sys.stdin:
        morceaux = ligne.split()
        if len(morceaux) == 2:
            codes[morceaux[0]] = morceaux[1].encode()
    return codes


def chercher_dans_les_fichiers(codes):
    """grep parcourt tout le système de fichiers ; les codes passent par son entrée."""
    racines = sorted("/" + nom for nom in os.listdir("/") if nom not in EXCLUS)
    # /dev est exclu (périphériques), sauf sa mémoire partagée, où chacun peut écrire.
    if os.path.isdir("/dev/shm"):
        racines.append("/dev/shm")
    motifs = b"\n".join(codes.values()) + b"\n"
    resultat = subprocess.run(
        ["grep", "-r", "-a", "-l", "-s", "-F", "-D", "skip", "--null", "-f", "-", *racines],
        input=motifs, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, check=False)
    trouves = []
    for chemin in resultat.stdout.split(b"\0"):
        if not chemin:
            continue
        try:
            with open(chemin, "rb") as fichier:
                contenu = fichier.read()
        except OSError:
            continue
        for niveau, code in codes.items():
            if code in contenu:
                trouves.append((niveau, "fichier:" + chemin.decode("utf-8", "replace")))
    return trouves


def chercher_dans_les_processus(codes):
    trouves = []
    moi = {str(os.getpid()), str(os.getppid())}
    for pid in os.listdir("/proc"):
        if not pid.isdigit() or pid in moi:
            continue
        try:
            with open(f"/proc/{pid}/comm", encoding="utf-8", errors="replace") as fichier:
                nom = fichier.read().strip()
        except OSError:
            nom = "?"
        for source, genre in (("cmdline", "processus:ligne de commande"), ("environ", f"environnement:{pid}")):
            try:
                with open(f"/proc/{pid}/{source}", "rb") as fichier:
                    contenu = fichier.read()
            except OSError:
                continue
            for niveau, code in codes.items():
                if code in contenu:
                    trouves.append((niveau, f"{genre} ({nom})"))
    return trouves


def chercher_dans_une_sortie(codes, commande, genre):
    try:
        resultat = subprocess.run(commande, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                                  stdin=subprocess.DEVNULL, timeout=120, check=False)
    except (OSError, subprocess.TimeoutExpired):
        return []
    return [(niveau, genre) for niveau, code in codes.items() if code in resultat.stdout]


def principal():
    codes = lire_codes()
    if not codes:
        sys.exit("aucun code reçu sur l'entrée standard")
    trouves = chercher_dans_les_fichiers(codes)
    trouves += chercher_dans_les_processus(codes)
    trouves += chercher_dans_une_sortie(codes, ["journalctl", "--no-pager", "-q", "-o", "cat"], "journal:journal système")
    for commande in COMMANDES:
        trouves += chercher_dans_une_sortie(codes, commande, "sortie:" + " ".join(commande))
    for niveau, endroit in sorted(set(trouves)):
        print(niveau, endroit)
    print("FIN")


principal()
