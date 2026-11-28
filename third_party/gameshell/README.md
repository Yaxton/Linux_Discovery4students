# GameShell (code tiers, non modifié)

GameShell est un jeu qui apprend à utiliser le terminal. C'est le parcours du matin de la journée découverte.

| | |
|---|---|
| Projet | https://github.com/phyver/GameShell |
| Licence | GNU GPL version 3, texte complet dans `LICENSE` |
| Version embarquée | v0.6.0 (commit `285d8b1a9d5078ef1da4ebf7e509b4db668479cd`, 18 novembre 2024) |
| Fichier | `gameshell.sh`, tel que publié : https://github.com/phyver/GameShell/releases/download/v0.6.0/gameshell.sh |
| SHA256 de `gameshell.sh` | `0090458391ba9e9fcd559ebb713e4a0fb13484290a020e6ca2b1f84008dc2cea` |

Le fichier `gameshell.sh` n'est pas modifié. Il est installé tel quel sur la machine du stagiaire, avec cette notice et la licence, et lancé par la commande `gameshell` de ce dépôt.

## Auteurs

GameShell est développé par Pierre Hyvernat (développeur principal) et Rodolphe Lepigre.

Missions : Pierre Hyvernat, Rodolphe Lepigre, Christophe Raffalli, Xavier Provencal, Clovis Eberhart, Sébastien Tavenas, Tiemen Duvillard.

Traduction italienne : Daniele Scasciafratte, Paolo Mauri, Marco Ciampa, Antonio Vivace, Lorenzo Millucci, Sirio Negri, Domenico Mammola, Leonardo Canello, @michirod, @serhack, WhiteShield, @gioisco.

Les dessins en caractères du jeu sont pour la plupart de Joan Stark (jgs).

## Ce que nous avons vérifié

- Version choisie : la dernière version étiquetée, plutôt que l'archive « latest » qui change sans prévenir.
- Sur la cible (Xubuntu 26.04.1), la suite de vérification du projet (`make check`, qui résout chaque mission avec sa solution automatique) passe pour les 44 missions quand un compilateur C et un affichage graphique sont présents. Sans compilateur, les missions sur les processus (29 à 31) se rabattent sur un script de secours qui ne fonctionne pas sur cette cible : le dépôt installe donc `gcc` et `libc6-dev` en plus des dépendances listées par le README de GameShell.
