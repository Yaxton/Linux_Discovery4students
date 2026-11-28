# Mémo des commandes Linux

Fichier généré par `tools/build-memo.py` à partir de `roles/memo/memo.source` : ne pas le modifier à la main.
La version imprimable sur une page A4 est `docs/memo-commandes.html`.

## Se déplacer

| Commande ou touche | Ce que ça fait |
|---|---|
| `pwd` | affiche le dossier où tu te trouves |
| `ls` | liste les fichiers du dossier |
| `ls -l` | liste avec les détails (propriétaire, droits, taille) |
| `ls -a` | liste aussi les fichiers cachés |
| `cd DOSSIER` | entre dans un dossier |
| `cd ..` | remonte d'un cran |
| `cd` | revient chez toi, dans ton dossier personnel |

## Lire et manipuler des fichiers

| Commande ou touche | Ce que ça fait |
|---|---|
| `cat FICHIER` | affiche le contenu d'un fichier |
| `less FICHIER` | affiche un long fichier page par page (q : quitter) |
| `head FICHIER` | affiche le début d'un fichier (tail : la fin) |
| `nano FICHIER` | modifie un fichier (Ctrl+O enregistre, Ctrl+X quitte) |
| `mkdir NOM` | crée un dossier |
| `cp ORIGINAL COPIE` | copie un fichier |
| `mv ANCIEN NOUVEAU` | déplace ou renomme un fichier |
| `rm FICHIER` | supprime un fichier, sans corbeille : attention ! |

## Chercher

| Commande ou touche | Ce que ça fait |
|---|---|
| `find DOSSIER -name NOM` | cherche un fichier par son nom |
| `grep MOT FICHIER` | affiche les lignes du fichier qui contiennent MOT |
| `COMMANDE \| grep MOT` | garde seulement les lignes qui contiennent MOT |
| `COMMANDE \| wc -l` | compte les lignes affichées par la commande |

## Obtenir de l'aide

| Commande ou touche | Ce que ça fait |
|---|---|
| `aide` | affiche ce mémo |
| `man COMMANDE` | ouvre le manuel d'une commande (q pour quitter) |
| `COMMANDE --help` | affiche une aide courte |

## Raccourcis du terminal

| Commande ou touche | Ce que ça fait |
|---|---|
| `Tab` | complète ce que tu tapes (touche à gauche du A) |
| `Flèche haut` | rappelle la commande précédente |
| `Ctrl+C` | arrête la commande en cours |
| `Ctrl+L` | efface l'écran |
| `Ctrl+Maj+C` | copie le texte sélectionné dans le terminal |
| `Ctrl+Maj+V` | colle dans le terminal |

## Touches utiles du clavier AZERTY

| Commande ou touche | Ce que ça fait |
|---|---|
| `\| (tube)` | AltGr + 6 |
| `~ (tilde)` | AltGr + 2 |
| `\ (barre inversée)` | AltGr + 8 |
| `/ (barre)` | Maj + la touche deux-points |
| `- (tiret)` | touche 6, sans Maj |
| `_ (tiret bas)` | touche 8, sans Maj |
| `> (supérieur)` | Maj + la touche < (à gauche du W) |
| `* (étoile)` | la touche à droite du ù |
| `$ (dollar)` | la touche à droite du ^ |

## La chasse aux codes

| Commande ou touche | Ce que ça fait |
|---|---|
| `gameshell` | lance le jeu du matin (gsh exit pour le quitter) |
| `mission` | affiche ta mission en cours |
| `indice` | donne un coup de pouce (trois par mission) |
| `valider CODE` | vérifie le code que tu as trouvé |
| `progression` | montre où tu en es |
