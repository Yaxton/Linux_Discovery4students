#!/usr/bin/env python3
"""Convertit une capture d'écran « xwd » en image PNG, sans dépendance.

Usage : xwd-en-png.py CAPTURE.xwd IMAGE.png

Sert au test T7 : l'écran virtuel de la cible est relevé avec xwd (paquet
x11-apps), puis converti ici, sur la machine de dev. Seul le format produit
par un serveur X ordinaire est lu : pixels sur 24 ou 32 bits (ZPixmap).
"""
import struct
import sys
import zlib


def bloc(nom, donnees):
    """Un bloc PNG : longueur, nom, données, somme de contrôle."""
    return struct.pack(">I", len(donnees)) + nom + donnees + struct.pack(">I", zlib.crc32(nom + donnees) & 0xFFFFFFFF)


def principal():
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    with open(sys.argv[1], "rb") as fichier:
        capture = fichier.read()
    entete = struct.unpack(">25I", capture[:100])
    taille_entete, _, forme, _, largeur, hauteur, _, ordre = entete[:8]
    bits_par_pixel, octets_par_ligne = entete[11], entete[12]
    nb_couleurs = entete[19]
    if forme != 2 or bits_par_pixel not in (24, 32):
        sys.exit(f"capture non prise en charge : format {forme}, {bits_par_pixel} bits par pixel")
    debut = taille_entete + nb_couleurs * 12
    pas = bits_par_pixel // 8
    lignes = []
    for rang in range(hauteur):
        ligne = capture[debut + rang * octets_par_ligne: debut + rang * octets_par_ligne + largeur * pas]
        if ordre == 0:
            bleu, vert, rouge = ligne[0::pas], ligne[1::pas], ligne[2::pas]
        else:
            rouge, vert, bleu = ligne[pas - 3::pas], ligne[pas - 2::pas], ligne[pas - 1::pas]
        pixels = bytearray(largeur * 3)
        pixels[0::3], pixels[1::3], pixels[2::3] = rouge, vert, bleu
        lignes.append(b"\x00" + bytes(pixels))
    image = (b"\x89PNG\r\n\x1a\n"
             + bloc(b"IHDR", struct.pack(">IIBBBBB", largeur, hauteur, 8, 2, 0, 0, 0))
             + bloc(b"IDAT", zlib.compress(b"".join(lignes), 6))
             + bloc(b"IEND", b""))
    with open(sys.argv[2], "wb") as fichier:
        fichier.write(image)
    print(f"{largeur} x {hauteur} pixels, {len(image)} octets")


principal()
