# Journée découverte Linux pour un stagiaire de 3e

Ce dépôt prépare en une seule commande une machine virtuelle Linux pour la journée d'un stagiaire de 3e : un jeu pour apprendre le terminal le matin, une chasse aux codes en autonomie l'après-midi, puis son premier serveur web à mettre en ligne et à dépanner, et un mémo des commandes.

Le jour J, personne ne peut déboguer. Tout ce qui est décrit ici a donc été exécuté sur une machine identique, depuis un état propre, par une boucle de test automatique. Les sorties réelles sont dans [`docs/rapport-tests.md`](docs/rapport-tests.md), avec la liste de ce qui reste à valider à la main.

## Ce que le stagiaire trouve sur la machine

| Moment | Activité | Commande |
|---|---|---|
| Matin | GameShell, un jeu en français qui apprend les commandes de base (44 missions) | `gameshell` |
| Après-midi | Chasse aux codes : 8 missions, une notion par mission, trois indices par mission | `mission`, `indice`, `valider`, `progression` |
| Ensuite, avec le grade d'administrateur | « Ton premier serveur web » : démarrer nginx, voir sa page dans un navigateur, la modifier, lire le journal des visites, puis réparer deux pannes annoncées par le ticket d'un faux client | `less /srv/site/LISEZ-MOI.txt` |
| Toute la journée | Mémo des commandes, raccourcis, touches du clavier AZERTY | `aide` |

À l'ouverture d'un terminal, un message d'accueil rappelle `aide`, `gameshell` et `mission`. La commande de la fiche du serveur web est donnée par le diplôme, à la fin de la chasse.

## Machine virtuelle attendue

- 2 processeurs virtuels, 4 Go de mémoire, 25 Go de disque, une carte réseau en NAT.
- N'importe quel hyperviseur (VirtualBox, VMware, Hyper-V) : rien ne dépend des additions invité. Les tests tournent sur Proxmox : les réglages propres à VirtualBox, non essayés, sont dans [`docs/jour-J.md`](docs/jour-J.md).
- Système installé depuis **une seule ISO, figée** :

| | |
|---|---|
| Fichier | `xubuntu-26.04.1-desktop-amd64.iso` |
| SHA256 | `0cd5160f72ae6b7a26be7a29248b60cbd579b9e6aa8fbd274e95264da0ade43d` |
| Téléchargement | https://cdimage.ubuntu.com/xubuntu/releases/26.04.1/release/xubuntu-26.04.1-desktop-amd64.iso |
| Choix à l'installation | français, clavier français, installation « Xubuntu Minimal » (l'installation complète « Xubuntu Desktop », cochée par défaut, passe aussi tous les tests) |

Le bootstrap refuse toute autre version du système.

## Le jour J, en bref

1. Créer la VM et installer le système depuis l'ISO ci-dessus, avec un compte admin à toi.
2. Ouvrir un terminal dans ta session et lancer une seule commande, en remplaçant le prénom :

   ```sh
   wget -qO- https://raw.githubusercontent.com/Yaxton/Linux_Discovery4students/v4/bootstrap.sh | sudo bash -s -- --prenom Alex
   ```

3. Attendre le bilan. S'il est vert (`BILAN : OK`), fermer ta session : sur l'écran de connexion, le stagiaire choisit son prénom, mot de passe `linux`.

La procédure complète, écran par écran, est dans [`docs/jour-J.md`](docs/jour-J.md) : création de la VM, installation du système, contrôle visuel, déroulé de la journée, solutions des missions.

Options du bootstrap : `--prenom PRENOM`, `--mot-de-passe MOT`, `--proxy URL`. Relancer la même commande ne casse rien : les codes et la progression sont conservés.

Derrière un proxy d'entreprise, la commande change, et un mot de passe ne s'écrit jamais après `--proxy` : voir [`docs/depannage.md`](docs/depannage.md), section 3.

En cas d'échec, une ligne `KO` dit ce qui ne va pas, suivie de sa correction quand il y en a une. Les pannes probables et leur correction en une commande sont dans [`docs/depannage.md`](docs/depannage.md).

## Durées mesurées

| Mesure | Durée | Objectif |
|---|---|---|
| Bootstrap en ligne sur machine propre | environ 1 min | moins de 5 min |
| Second passage (rien à faire) | environ 30 s | |

Ces durées sont celles du lab de test, sur une connexion rapide. Le bootstrap télécharge des paquets : compter davantage sur une connexion lente.

## Commandes de l'encadrant

```sh
sudo decouverte-admin verifier      # la machine est-elle prête ? une ligne OK ou KO par contrôle
sudo decouverte-admin etat          # où en est le stagiaire : missions, indices, grade
sudo decouverte-admin reset         # remet la chasse aux codes à zéro, avec de nouveaux codes
sudo decouverte-admin promouvoir    # donne au stagiaire le grade d'administrateur (groupe sudo)
sudo decouverte-admin retrograder   # lui retire ce grade
sudo decouverte-admin incident 1    # panne sur son site web : le serveur s'arrête, un ticket l'attend
sudo decouverte-admin incident 2    # autre panne : la page perd ses droits (erreur 403), second ticket
sudo decouverte-admin reparer       # remet son site web en état, quel que soit l'état de départ
sudo decouverte-admin clavier       # règle le clavier en français (AZERTY), puis fait choisir de nouveau ton mot de passe
```

Elles se tapent sous ton compte. Depuis un terminal du stagiaire, hors de GameShell : `su - TON_COMPTE`, la commande, puis `exit`.

## Organisation du dépôt

```text
bootstrap.sh            la commande du jour J
site.yml, roles/        configuration de la machine par Ansible, un rôle par composant
ctf/niveaux/NN-nom/     un dossier par mission : énoncé, indices, mise en place, contrôle
ctf/mots.txt            les mots dont sont faits les codes
third_party/gameshell/  GameShell, copié tel quel, avec sa licence et ses auteurs
tools/                  outils de la machine de dev (remise à zéro du lab, fabrication du mémo, publication)
tests/                  boucle de test complète : tests/run-all.sh
docs/                   procédure du jour J, dépannage, mémo, journal des décisions, rapports de tests
```

Ajouter une mission revient à ajouter un dossier dans `ctf/niveaux/` : le moteur n'est pas à modifier.

## Tester

La boucle de test part d'une VM cible remise à son état propre, lance le bootstrap comme le jour J, puis joue le rôle du stagiaire : elle résout les 8 missions avec les seules commandes des indices, cherche les codes dans tout ce que le stagiaire peut lire, redémarre la machine, joue GameShell, puis suit la fiche du serveur web et répare chaque panne avec les seules commandes des tickets.

```sh
cp .env.lab.exemple .env.lab     # puis adapter au lab
tests/run-all.sh                 # cycle complet, sans intervention
TESTS=TE tests/run-all.sh        # après une publication : la commande ci-dessus, depuis l'adresse publique
```

La cible de test ne diffère d'une machine du jour J que par un serveur SSH et un sudo sans mot de passe pour le compte admin (détail dans `docs/journal.md`).

Le cycle passe sur trois installations de départ, chacune avec son rapport : minimale sans réseau ([rapport](docs/rapport-tests.md)), minimale faite à la main avec réseau ([rapport](docs/rapport-tests-installation-en-ligne.md)), complète « Xubuntu Desktop » ([rapport](docs/rapport-tests-installation-complete.md)).

## Crédits

GameShell est l'œuvre de Pierre Hyvernat, Rodolphe Lepigre et de leurs contributeurs, sous licence GPL version 3 : https://github.com/phyver/GameShell. Voir [`third_party/gameshell/README.md`](third_party/gameshell/README.md).
