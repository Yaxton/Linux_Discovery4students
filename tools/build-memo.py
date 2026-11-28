#!/usr/bin/env python3
"""Fabrique les trois formes du mémo à partir de sa source unique.

    tools/build-memo.py            écrit les fichiers
    tools/build-memo.py --verifier rend 1 si un fichier n'est pas à jour

Source  : roles/memo/memo.source
Sorties : roles/memo/files/memo-commandes.txt (installé chez le stagiaire, affiché par « aide »)
          docs/memo-commandes.md
          docs/memo-commandes.html (imprimable sur une page A4)
"""
import html
import pathlib
import sys

RACINE = pathlib.Path(__file__).resolve().parent.parent
SOURCE = RACINE / "roles/memo/memo.source"


def lire_source():
    titre = ""
    sections = []
    for ligne in SOURCE.read_text(encoding="utf-8").splitlines():
        ligne = ligne.rstrip()
        if not ligne or ligne.startswith("#"):
            continue
        if ligne.startswith("== "):
            sections.append((ligne[3:], []))
        elif ligne.startswith("= "):
            titre = ligne[2:]
        else:
            commande, separateur, explication = ligne.partition(" :: ")
            if not separateur or not sections:
                sys.exit(f"ligne mal formée dans {SOURCE.name} : {ligne}")
            sections[-1][1].append((commande, explication))
    return titre, sections


def en_texte(titre, sections):
    largeur = max(len(commande) for _, lignes in sections for commande, _ in lignes)
    sortie = [titre.upper(), "=" * len(titre), ""]
    for nom, lignes in sections:
        sortie += [nom, "-" * len(nom)]
        sortie += [f"  {commande.ljust(largeur)}  {explication}" for commande, explication in lignes]
        sortie.append("")
    return "\n".join(sortie)


def en_markdown(titre, sections):
    sortie = [f"# {titre}", "",
              "Fichier généré par `tools/build-memo.py` à partir de `roles/memo/memo.source` : ne pas le modifier à la main.",
              "La version imprimable sur une page A4 est `docs/memo-commandes.html`.", ""]
    for nom, lignes in sections:
        sortie += [f"## {nom}", "", "| Commande ou touche | Ce que ça fait |", "|---|---|"]
        for commande, explication in lignes:
            sortie.append(f"| `{commande.replace('|', chr(92) + '|')}` | {explication.replace('|', chr(92) + '|')} |")
        sortie.append("")
    return "\n".join(sortie)


def en_html(titre, sections):
    blocs = []
    for nom, lignes in sections:
        rangees = "\n".join(
            f"<tr><td class=\"c\">{html.escape(commande)}</td><td>{html.escape(explication)}</td></tr>"
            for commande, explication in lignes)
        blocs.append(f"<section>\n<h2>{html.escape(nom)}</h2>\n<table>\n{rangees}\n</table>\n</section>")
    corps = "\n".join(blocs)
    return f"""<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<title>{html.escape(titre)}</title>
<style>
@page {{ size: A4; margin: 10mm; }}
body {{ font-family: sans-serif; font-size: 8.6pt; margin: 0; color: #111; }}
h1 {{ font-size: 15pt; margin: 0 0 3mm 0; }}
main {{ column-count: 2; column-gap: 7mm; }}
section {{ break-inside: avoid; margin-bottom: 2.5mm; }}
h2 {{ font-size: 10pt; margin: 0 0 1mm 0; border-bottom: 1px solid #333; }}
table {{ border-collapse: collapse; width: 100%; }}
td {{ padding: 0.5mm 1mm 0.5mm 0; vertical-align: top; }}
td.c {{ font-family: monospace; font-weight: bold; white-space: nowrap; width: 1%; padding-right: 3mm; }}
</style>
</head>
<body>
<h1>{html.escape(titre)}</h1>
<main>
{corps}
</main>
</body>
</html>
"""


def principal():
    titre, sections = lire_source()
    sorties = {
        RACINE / "roles/memo/files/memo-commandes.txt": en_texte(titre, sections),
        RACINE / "docs/memo-commandes.md": en_markdown(titre, sections),
        RACINE / "docs/memo-commandes.html": en_html(titre, sections),
    }
    perimes = []
    for chemin, contenu in sorties.items():
        if not contenu.endswith("\n"):
            contenu += "\n"
        if "--verifier" in sys.argv[1:]:
            if not chemin.exists() or chemin.read_text(encoding="utf-8") != contenu:
                perimes.append(str(chemin.relative_to(RACINE)))
        else:
            chemin.write_text(contenu, encoding="utf-8")
            print(f"écrit : {chemin.relative_to(RACINE)}")
    if perimes:
        print("pas à jour : " + ", ".join(perimes))
        sys.exit(1)


principal()
