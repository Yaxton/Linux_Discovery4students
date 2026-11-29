#!/usr/bin/env python3
"""Pilote un programme interactif dans un pseudo-terminal, pour les tests.

Usage : pilote-pty.py DOSSIER SCENARIO -- COMMANDE [ARGUMENTS...]

SCENARIO est un fichier texte, une étape par ligne :
    attendre SECONDES          lit la sortie pendant ce temps
    jusqu'a SECONDES MOTIF     lit jusqu'à voir MOTIF (expression régulière), SECONDES au plus
    taper TEXTE                envoie TEXTE suivi de Entrée
    ecrire TEXTE               envoie TEXTE seul (dans un éditeur de texte)
    touche NOM                 envoie une touche : entree, espace, q, ctrl-c, ctrl-d,
                               ctrl-o, ctrl-x, retour (la touche Entrée telle
                               qu'un éditeur plein écran la reçoit)
Tout ce que le programme affiche est recopié sur la sortie standard, sans les
séquences de couleur. Le code de retour est 0 si chaque « jusqu'a » a vu son
motif, 1 sinon. Les variables PILOTE_LIGNES et PILOTE_COLONNES règlent la taille
du terminal (50 lignes de 160 colonnes par défaut).
"""
import fcntl
import os
import pty
import re
import select
import struct
import sys
import termios
import time

SEQUENCES = re.compile(rb"\x1b\[[0-9;?]*[ -/]*[@-~]|\x1b\][^\x07\x1b]*(\x07|\x1b\\)|\x1b[()][A-Za-z0-9]|\x1b[=>]|\r")
TOUCHES = {"entree": b"\n", "espace": b" ", "q": b"q", "ctrl-c": b"\x03", "ctrl-d": b"\x04",
           "ctrl-o": b"\x0f", "ctrl-x": b"\x18", "retour": b"\r"}


def lire(descripteur, duree, motif=None):
    """Lit pendant `duree` secondes, ou jusqu'à ce que `motif` apparaisse."""
    fin = time.monotonic() + duree
    donnees = b""
    while time.monotonic() < fin:
        prets, _, _ = select.select([descripteur], [], [], 0.2)
        if not prets:
            continue
        try:
            bloc = os.read(descripteur, 65536)
        except OSError:
            break
        if not bloc:
            break
        donnees += bloc
        if motif is not None and re.search(motif, SEQUENCES.sub(b"", donnees).decode("utf-8", "replace")):
            return donnees, True
    return donnees, motif is None


def principal():
    if "--" not in sys.argv or len(sys.argv) < 5:
        sys.exit(__doc__)
    separateur = sys.argv.index("--")
    dossier, scenario = sys.argv[1], sys.argv[2]
    commande = sys.argv[separateur + 1:]
    with open(scenario, encoding="utf-8") as fichier:
        etapes = [ligne.rstrip("\n") for ligne in fichier if ligne.strip() and not ligne.startswith("#")]

    pid, descripteur = pty.fork()
    if pid == 0:
        os.chdir(dossier)
        os.environ["TERM"] = "xterm"
        os.execvp(commande[0], commande)
    lignes = int(os.environ.get("PILOTE_LIGNES", "50"))
    colonnes = int(os.environ.get("PILOTE_COLONNES", "160"))
    fcntl.ioctl(descripteur, termios.TIOCSWINSZ, struct.pack("HHHH", lignes, colonnes, 0, 0))

    echecs = 0
    for etape in etapes:
        action, _, reste = etape.partition(" ")
        if action == "attendre":
            donnees, _ = lire(descripteur, float(reste))
        elif action == "jusqu'a":
            delai, _, motif = reste.partition(" ")
            donnees, vu = lire(descripteur, float(delai), motif)
            if not vu:
                echecs += 1
                donnees += f"\n[pilote] MOTIF NON VU en {delai} s : {motif}\n".encode()
        elif action == "taper":
            os.write(descripteur, reste.encode() + b"\n")
            donnees = f"\n[pilote] taper : {reste}\n".encode()
        elif action == "ecrire":
            os.write(descripteur, reste.encode())
            donnees = f"\n[pilote] ecrire : {reste}\n".encode()
        elif action == "touche":
            os.write(descripteur, TOUCHES[reste.strip()])
            donnees = f"\n[pilote] touche : {reste}\n".encode()
        else:
            sys.exit(f"étape inconnue : {etape}")
        sys.stdout.write(SEQUENCES.sub(b"", donnees).decode("utf-8", "replace"))
        sys.stdout.flush()

    donnees, _ = lire(descripteur, 2)
    sys.stdout.write(SEQUENCES.sub(b"", donnees).decode("utf-8", "replace"))
    try:
        os.kill(pid, 15)
    except ProcessLookupError:
        pass
    sys.exit(1 if echecs else 0)


principal()
