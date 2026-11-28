# Rapport de tests

Rapport écrit par `tests/run-all.sh`. Toutes les sorties ci-dessous sont réelles.

| | |
|---|---|
| Date | 2026-11-28 14:23:24 CET |
| ISO de référence | `xubuntu-26.04.1-desktop-amd64.iso` |
| SHA256 de l'ISO | `0cd5160f72ae6b7a26be7a29248b60cbd579b9e6aa8fbd274e95264da0ade43d` |
| `media-info` de la cible | Xubuntu 26.04.1 LTS "Resolute Raccoon" - Release amd64 (20260826.1) |
| Commit | `5b42c96` (arbre de travail identique au commit : non) |
| Tests demandés | T10 T9 T1 T2 T6 |
| Durée du bootstrap (T1) | 35 s |
| Durée du second passage (T2) | 13 s |
| Durée du cycle | 309 s |
| Résultat | 28 OK, 0 KO |

## Résultats

| Test | Résultat | Détail |
|---|---|---|
| T10 | OK | bash -n : 13 scripts sans erreur de syntaxe |
| T10 | OK | python3 -m py_compile : scripts Python sans erreur de syntaxe |
| T10 | OK | shellcheck : aucun avertissement |
| T10 | OK | ansible.cfg ne fixe aucun inventaire |
| T10 | OK | ansible-playbook --syntax-check |
| T10 | OK | ansible-lint : aucun avertissement |
| T9 | OK | mauvais OS simulé : refus propre (code 1, message « Système non prévu ») |
| T9 | OK | disque insuffisant simulé : refus propre (code 1, message « Espace disque libre insuffisant ») |
| T9 | OK | ni réseau ni bundle : refus propre (code 1, message « Miroir apt injoignable ») |
| T9 | OK | lancement sans sudo : refus propre (code 2, message « doit être lancé en root ») |
| T9 | OK | téléchargement tronqué : rien n'est exécuté (code 2) |
| T9 | OK | option inconnue : refus propre (code 2, message « Option inconnue ») |
| T9 | OK | après ces refus, la cible est intacte (ni dépôt, ni compte, ni git, ni ansible) |
| T1 | OK | code de retour 0, bilan vert, durée 0 min 35 s |
| T1 | OK | objectif de durée tenu : 35 s pour 300 s au plus |
| T2 | OK | code de retour 0, bilan vert, durée 13 s |
| T2 | OK | Ansible n'a rien modifié (changed=0) |
| T2 | OK | codes et progression inchangés (même empreinte de /var/lib/decouverte) |
| T6 | OK | première partie jouée sans blocage par la commande gameshell |
| T6 | OK | le jeu démarre en français |
| T6 | OK | la première mission s'affiche |
| T6 | OK | la mission 1 est validée |
| T6 | OK | à la sortie, la sauvegarde existe et le dossier de travail du jeu est retiré |
| T6 | OK | la commande gameshell reprend la sauvegarde, sur la mission 2 |
| T6 | OK | la mission 2 s'affiche après reprise |
| T6 | OK | après une coupure brutale, le jeu repart sur la mission 2 et ne laisse aucun dossier de travail |
| T6 | OK | les 44 missions de GameShell v0.6.0 sont résolues par leur solution automatique sur la cible |
| T9 | OK | verrou dpkg tenu 75 s au lancement : attente annoncée puis bilan vert (111 s) |

## Sorties réelles

### T1

```text
Journée découverte Linux : préparation de la machine
Journal complet : /var/log/decouverte-bootstrap.log

[1/8] Contrôles préalables
  OK  Système : ubuntu 26.04 amd64
  OK  Espace disque libre : 15851 Mo
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-28 14:19:13
  OK  Clavier : fr
  OK  Miroir apt joignable : http://archive.ubuntu.com/ubuntu/
  OK  Dépôt git joignable : git://127.0.0.1:19418/decouverte-linux

[2/8] Mises à jour automatiques en pause
  OK  Aucune mise à jour en cours, dpkg est en état.

[3/8] Index des paquets
  OK  Index des paquets à jour.

[4/8] Outils de base (git, ansible-core)
  OK  git version 2.53.0, ansible-core 2.20.1

[5/8] Récupération du dépôt
  OK  Dépôt en place dans /opt/decouverte (commit 5795862).

[6/8] Configuration de la machine (quelques minutes)
  OK  Configuration appliquée (changed=19).

[7/8] Nettoyage
  OK  Fichiers temporaires supprimés, dépôt et journal réservés à root.

[8/8] Vérification
  OK  30 contrôles passés.

================ BILAN ================
OK  système
OK  paquets
OK  comptes
OK  gameshell
Ansible : localhost                  : ok=23   changed=19   unreachable=0    failed=0    skipped=1    rescued=0    ignored=0   
Commit : 5795862    Durée : 0 min 35 s

BILAN : OK. La machine est prête. Ferme ta session, le stagiaire ouvre la session « stagiaire ».
```

### T10

```text
Scripts contrôlés : 13
  bootstrap.sh
  roles/base/files/decouverte-admin
  roles/base/files/verif-base.sh
  roles/comptes/files/verif-comptes.sh
  roles/gameshell/files/gameshell
  roles/gameshell/files/verif-gameshell.sh
  tests/lib.sh
  tests/run-all.sh
  tests/t01-bootstrap.sh
  tests/t06-gameshell.sh
  tests/t09-prealables.sh
  tests/t10-qualite.sh
  tools/lab-reset.sh
--- shellcheck 0.11.0
--- inventaire résolu par ansible.cfg
ANSIBLE_NOCOWS(/home/ubuntu/decouverte-linux/ansible.cfg) = True
CONFIG_FILE() = /home/ubuntu/decouverte-linux/ansible.cfg
DEFAULT_LOCAL_TMP(env: ANSIBLE_LOCAL_TEMP) = /home/ubuntu/decouverte-linux/dist/rapports/20261128-141815/.ansible/ansible-local-282150vzb2igf2
DEFAULT_NO_TARGET_SYSLOG(/home/ubuntu/decouverte-linux/ansible.cfg) = True
DEFAULT_ROLES_PATH(/home/ubuntu/decouverte-linux/ansible.cfg) = ['/home/ubuntu/decouverte-linux/roles']
DISPLAY_SKIPPED_HOSTS(/home/ubuntu/decouverte-linux/ansible.cfg) = False
INTERPRETER_PYTHON(/home/ubuntu/decouverte-linux/ansible.cfg) = /usr/bin/python3
RETRY_FILES_ENABLED(/home/ubuntu/decouverte-linux/ansible.cfg) = False

GALAXY_SERVERS:
--- ansible-playbook --syntax-check

playbook: site.yml
--- 
/usr/lib/python3/dist-packages/pathspec/pathspec.py:260: DeprecationWarning: GitWildMatchPattern ('gitwildmatch') is deprecated. Use 'gitignore' for GitIgnoreBasicPattern or GitIgnoreSpecPattern instead.
  patterns = [pattern_factory(line) for line in lines if line]
/usr/lib/python3/dist-packages/pathspec/pattern.py:125: DeprecationWarning: GitWildMatchPattern ('gitwildmatch') is deprecated. Use 'gitignore' for GitIgnoreBasicPattern or GitIgnoreSpecPattern instead.
  regex, include = self.pattern_to_regex(pattern)

Passed: 0 failure(s), 0 warning(s) in 6 files processed of 12 encountered. Last profile that met the validation criteria was 'production'.
```

### T2

```text
Journée découverte Linux : préparation de la machine
Journal complet : /var/log/decouverte-bootstrap.log

[1/8] Contrôles préalables
  OK  Système : ubuntu 26.04 amd64
  OK  Espace disque libre : 15689 Mo
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-28 14:19:49
  OK  Clavier : fr
  OK  Miroir apt joignable : http://archive.ubuntu.com/ubuntu/
  OK  Dépôt git joignable : git://127.0.0.1:19418/decouverte-linux

[2/8] Mises à jour automatiques en pause
  OK  Aucune mise à jour en cours, dpkg est en état.

[3/8] Index des paquets
  OK  Index des paquets à jour.

[4/8] Outils de base (git, ansible-core)
  OK  git version 2.53.0, ansible-core 2.20.1

[5/8] Récupération du dépôt
  OK  Dépôt en place dans /opt/decouverte (commit 5795862).

[6/8] Configuration de la machine (quelques minutes)
  OK  Configuration appliquée (changed=0).

[7/8] Nettoyage
  OK  Fichiers temporaires supprimés, dépôt et journal réservés à root.

[8/8] Vérification
  OK  30 contrôles passés.

================ BILAN ================
OK  système
OK  paquets
OK  comptes
OK  gameshell
Ansible : localhost                  : ok=22   changed=0    unreachable=0    failed=0    skipped=2    rescued=0    ignored=0   
Commit : 5795862    Durée : 0 min 14 s

BILAN : OK. La machine est prête. Ferme ta session, le stagiaire ouvre la session « stagiaire ».
```

### T6-apres-coupure-reprise

```text
Reprise de ta partie GameShell. Pour quitter : gsh exit

  |                                            |
--+--------------------------------------------+--
  | Tapez la commande                          |
  |     $ gsh help                             |
  | pour obtenir la liste des commandes "gsh". |
--+--------------------------------------------+--
  |                                            |

[mission 2] $ 
[pilote] touche : entree


[utilisez 'gsh help' pour obtenir une liste de commandes possibles]
[mission 2] $ 
[pilote] taper : gsh goal
gsh goal

  _______________________________________________________________________________________________________________________________________
 /  __                                                                                                                               __  \
|  /  \   Objectif                                                                                                                  /  \  |
|\ \   |  ========                                                                                                                 |   / /|
| \___/|                                                                                                                           |\___/ |
|      |  Allez dans la cave du château.                                                                                           |      |
|      |                                                                                                                           |      |
|      |                                                                                                                           |      |
|      |  Objectif secondaire                                                                                                      |      |
|      |  -------------------                                                                                                      |      |
|      |                                                                                                                           |      |
|      |  Apprenez à faire la différence entre ``cd -`` et ``cd ..``.                                                              |      |
|      |                                                                                                                           |      |
|      |                                                                                                                           |      |
|      |  Commandes utiles                                                                                                         |      |
|      |  ================                                                                                                         |      |
|      |                                                                                                                           |      |
|      |  cd -                                                                                                                     |      |
|      |    Retourne dans le lieu précédent.                                                                                       |      |
|      |                                                                                                                           |      |
|      |  cd ..                                                                                                                    |      |
|      |    Se déplace dans le répertoire parent (le lieu qui se trouve "avant" le lieu actuel dans la liste donnée par ``pwd``).  |      |
|      |                                                                                                                           |      |
|      |  pwd                                                                                                                      |      |
|      |    Affiche la position actuelle.                                                                                          |      |
|      |                                                                                                                           |      |
 \     |___________________________________________________________________________________________________________________________|     /
  \___/                                                                                                                             \___/


[utilisez 'gsh help' pour obtenir une liste de commandes possibles]
[mission 2] $ 
[pilote] taper : gsh exit
gsh exit
exit
```

### T6-apres-coupure

```text
gameshell
gameshell-save.sh
gameshell.sh
```

### T6-coupure

```text
Reprise de ta partie GameShell. Pour quitter : gsh exit

  |                                            |
--+--------------------------------------------+--
  | Tapez la commande                          |
  |     $ gsh help                             |
  | pour obtenir la liste des commandes "gsh". |
--+--------------------------------------------+--
  |                                            |

[mission 2] $ 
[pilote] touche : entree


[utilisez 'gsh help' pour obtenir une liste de commandes possibles]
[mission 2] $ ```

### T6-partie

```text
Lancement de GameShell. Appuie sur Entrée quand le jeu le demande. Pour quitter : gsh exit
  ____                      ____  _          _ _
 / ___| __ _ _ __ ___   ___/ ___|| |__   ___| | |
| |  _ / _` | '_ ` _ \ / _ \___ \| '_ \ / _ \ | |
| |_| | (_| | | | | | |  __/___) | | | |  __/ | |
 \____|\__,_|_| |_| |_|\___|____/|_| |_|\___|_|_|

                             _
                           _/ \
          _               /    \
         / \_   __       /\/\  /\
        /    \ /  \     /    \/  \
       /\/\  /\    `--./.'-    `-.\
      /    \/  ' ^ _    _  _
    /\ ____..      YY  Y     _   |~  _
   /._/  _ \_        Y  Y   [_]--'--[_]
  / / .'/#\_ `-.    Y  YY   |'|""`""|'|
    .-_/#@##\  `\"" ' Y     | | /^\ | |
   " "'"''"'"'''" '         |_|_|I|_|_|

Appuyez sur Entrée pour continuer.
[pilote] touche : entree

 __^__                                                                                                                                      __^__
( ___ )------------------------------------------------------------------------------------------------------------------------------------( ___ )
 |   |                                                                                                                                      |   |
 | / |  Bienvenue dans GameShell !                                                                                                          | \ |
 | / |                                                                                                                                      | \ |
 | / |  Utiliser et gérer un ordinateur avec un système d'exploitation de type Unix (comme Linux, BSD ou macOS) demande l'utilisation       | \ |
 | / |  d'une interface en ligne de commande appelée "shell". Dans ce jeu vous allez apprendre à utiliser le shell au travers de diverses   | \ |
 | / |  missions impliquant des tâches habituelles comme :                                                                                  | \ |
 | / |    - créer des répertoires,                                                                                                          | \ |
 | / |    - créer, éditer ou visualiser des fichiers,                                                                                       | \ |
 | / |    - chercher les fichiers satisfaisant certains critères,                                                                           | \ |
 | / |    - lancer ou arrêter des programmes,                                                                                               | \ |
 | / |    - etc.                                                                                                                            | \ |
 | / |                                                                                                                                      | \ |
 | / |  Durant votre aventure il vous sera demandé de vous rendre dans des lieux, d'interagir avec des personnages, et de trouver des       | \ |
 | / |  objets. Cependant, gardez à l'esprit que tous ces éléments du jeu font référence à des concepts standards : des répertoires, des    | \ |
 | / |  programmes, et des fichiers (avec un contenu qui peut être aléatoire). Ainsi, par exemple :                                         | \ |
 | / |    - "construire une hutte" signifie créer un dossier "Hutte",                                                                       | \ |
 | / |    - "mettre la pièce dans le coffre" signifie déplacer un fichier "piece" dans un répertoire "Coffre".                              | \ |
 |___|                                                                                                                                      |___|
(_____)------------------------------------------------------------------------------------------------------------------------------------(_____)


Appuyez sur Entrée pour continuer.
[pilote] touche : entree


  |                                                     |
--+-----------------------------------------------------+--
  | Utilisez la commande                                |
  |   $ gsh goal                                        |
  | pour découvrir votre première mission.              |
  |                                                     |
  | Vous pouvez vérifier si l'objectif est atteint avec |
  |   $ gsh check                                       |
  |                                                     |
  | La commande                                         |
  |   $ gsh help                                        |
  | affiche la liste des commandes (gsh) disponibles.   |
--+-----------------------------------------------------+--
  |                                                     |

[mission 1] $ 
[pilote] touche : entree


[utilisez 'gsh help' pour obtenir une liste de commandes possibles]
[mission 1] $ 
[pilote] taper : gsh goal
gsh goal

      __________________________________________________________________________________________________________________________________
    / \                                                                                                                                 \.
   |   | Objectif                                                                                                                       |.
    \_ | ========                                                                                                                       |.
       |                                                                                                                                |.
       | Allez tout en haut du donjon.                                                                                                  |.
       |                                                                                                                                |.
       |                                                                                                                                |.
       | Commandes utiles                                                                                                               |.
       | ================                                                                                                               |.
       |                                                                                                                                |.
       | cd LIEU                                                                                                                        |.
       |   Se déplace vers le lieu donné.                                                                                               |.
       |   Note : ``cd`` est une abréviation pour "change directory".                                                                   |.
       |                                                                                                                                |.
       | ls                                                                                                                             |.
       |   Liste les lieux accessibles depuis la position actuelle.                                                                     |.
       |   Note : ``ls`` est une abréviation pour "liste".                                                                              |.
       |                                                                                                                                |.
       | pwd                                                                                                                            |.
       |   Affiche la position actuelle.                                                                                                |.
       |   Note : ``pwd`` est une abréviation pour "print working directory".                                                           |.
       |                                                                                                                                |.
       | gsh check                                                                                                                      |.
       |   Vérifie si l'objectif de la mission a été atteint.                                                                           |.
       |                                                                                                                                |.
       | gsh reset                                                                                                                      |.
       |   Ré-initialise la mission au début.                                                                                           |.
       |                                                                                                                                |.
       |                                                                                                                                |.
       | Remarque                                                                                                                       |.
       | --------                                                                                                                       |.
       |                                                                                                                                |.
       | Les termes apparaissant en MAJUSCULES dans les commandes sont des méta-variables : vous devez les remplacer par des valeurs    |.
       | (chaines de caractères) appropriées.                                                                                           |.
       |                                                                                                                                |.
       | La plupart des systèmes de fichiers différencient les caractères majuscules et minuscules. Faites attention à utiliser le bon  |.
       | chemin.                                                                                                                        |.
       |   _____________________________________________________________________________________________________________________________|___
       |  /                                                                                                                                /.
       \_/________________________________________________________________________________________________________________________________/.


[utilisez 'gsh help' pour obtenir une liste de commandes possibles]
[mission 1] $ 
[pilote] taper : cd Chateau/Donjon/Premier_etage/Deuxieme_etage/Haut_du_donjon
cd Chateau/Donjon/Premier_etage/Deuxieme_etage/Haut_du_donjon

[utilisez 'gsh help' pour obtenir une liste de commandes possibles]
[mission 1] $ 
[pilote] taper : gsh check
gsh check

Bravo, vous avez réussi la mission 1 !


  |                                            |
--+--------------------------------------------+--
  | Tapez la commande                          |
  |     $ gsh help                             |
  | pour obtenir la liste des commandes "gsh". |
--+--------------------------------------------+--
  |                                            |

[mission 2] $ 
[pilote] taper : gsh exit
gsh exit
exit
```

### T6-reprise

```text
Reprise de ta partie GameShell. Pour quitter : gsh exit

  |                                            |
--+--------------------------------------------+--
  | Tapez la commande                          |
  |     $ gsh help                             |
  | pour obtenir la liste des commandes "gsh". |
--+--------------------------------------------+--
  |                                            |

[mission 2] $ 
[pilote] touche : entree


[utilisez 'gsh help' pour obtenir une liste de commandes possibles]
[mission 2] $ 
[pilote] taper : gsh goal
gsh goal

  .-----------------------------------------------------------------------------------------------------------------------------------------.
 /  .-.                                                                                                                                 .-.  \
|  /   \                                                                                                                               /   \  |
| |\_.  |   Objectif                                                                                                                  |    /| |
|\|  | /|   ========                                                                                                                  |\  | |/|
| `---' |                                                                                                                             | `---' |
|       |   Allez dans la cave du château.                                                                                            |       |
|       |                                                                                                                             |       |
|       |                                                                                                                             |       |
|       |   Objectif secondaire                                                                                                       |       |
|       |   -------------------                                                                                                       |       |
|       |                                                                                                                             |       |
|       |   Apprenez à faire la différence entre ``cd -`` et ``cd ..``.                                                               |       |
|       |                                                                                                                             |       |
|       |                                                                                                                             |       |
|       |   Commandes utiles                                                                                                          |       |
|       |   ================                                                                                                          |       |
|       |                                                                                                                             |       |
|       |   cd -                                                                                                                      |       |
|       |     Retourne dans le lieu précédent.                                                                                        |       |
|       |                                                                                                                             |       |
|       |   cd ..                                                                                                                     |       |
|       |     Se déplace dans le répertoire parent (le lieu qui se trouve "avant" le lieu actuel dans la liste donnée par ``pwd``).   |       |
|       |                                                                                                                             |       |
|       |   pwd                                                                                                                       |       |
|       |     Affiche la position actuelle.                                                                                           |       |
|       |                                                                                                                             |       |
|       |-----------------------------------------------------------------------------------------------------------------------------|       |
\       |                                                                                                                             |       /
 \     /                                                                                                                               \     /
  `---'                                                                                                                                 `---'


[utilisez 'gsh help' pour obtenir une liste de commandes possibles]
[mission 2] $ 
[pilote] taper : gsh exit
gsh exit
exit
```

### T6-toutes-missions

```text
GNU bash, version 5.3.9(1)-release (x86_64-pc-linux-gnu)
awk --version
mawk 1.3.4 20260129
44 missions réussies en utilisant le script auto.sh : 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44
```

### T9-disque

```text
Journée découverte Linux : préparation de la machine
Journal complet : /var/log/decouverte-bootstrap.log

[1/8] Contrôles préalables
  OK  Système : ubuntu 26.04 amd64
  KO  Espace disque libre insuffisant : 1024 Mo (minimum 5120 Mo)
      -> Agrandis le disque de la VM (25 Go conseillés) ou libère de la place : sudo apt-get clean
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-28 14:18:32
  OK  Clavier : fr
  OK  Miroir apt joignable : http://archive.ubuntu.com/ubuntu/
  OK  Dépôt git joignable : git://127.0.0.1:19418/decouverte-linux

BILAN : KO. 1 contrôle(s) préalable(s) en échec, rien n'a été modifié.
Corrige puis relance la même commande.
```

### T9-mauvais-os

```text
Journée découverte Linux : préparation de la machine
Journal complet : /var/log/decouverte-bootstrap.log

[1/8] Contrôles préalables
  KO  Système non prévu : debian 12 amd64 (attendu : ubuntu 26.04 amd64)
      -> Réinstalle la VM depuis l'ISO de référence indiquée dans le README.
  OK  Espace disque libre : 15851 Mo
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-28 14:18:31
  OK  Clavier : fr
  OK  Miroir apt joignable : http://archive.ubuntu.com/ubuntu/
  OK  Dépôt git joignable : git://127.0.0.1:19418/decouverte-linux

BILAN : KO. 1 contrôle(s) préalable(s) en échec, rien n'a été modifié.
Corrige puis relance la même commande.
```

### T9-option

```text
KO  Option inconnue : --option-inconnue (voir --aide).
```

### T9-sans-reseau

```text
Journée découverte Linux : préparation de la machine
Journal complet : /var/log/decouverte-bootstrap.log

[1/8] Contrôles préalables
  OK  Système : ubuntu 26.04 amd64
  OK  Espace disque libre : 15851 Mo
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-28 14:19:02
  OK  Clavier : fr
  KO  Miroir apt injoignable : http://archive.ubuntu.com/ubuntu/
      -> Vérifie le réseau de la VM (carte en NAT, câble branché), ajoute --proxy URL s'il y a un proxy, ou utilise l'ISO hors ligne.
  OK  Dépôt git joignable : git://127.0.0.1:19418/decouverte-linux

BILAN : KO. 1 contrôle(s) préalable(s) en échec, rien n'a été modifié.
Corrige puis relance la même commande.
```

### T9-sans-root

```text
KO  Ce script doit être lancé en root. Relance la même commande avec sudo devant bash.
```

### T9-tronque

```text
bash: line 195: unexpected EOF while looking for matching `"'
```

### T9-verrou

```text
Journée découverte Linux : préparation de la machine
Journal complet : /var/log/decouverte-bootstrap.log

[1/8] Contrôles préalables
  OK  Système : ubuntu 26.04 amd64
  OK  Espace disque libre : 15851 Mo
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-28 14:21:33
  OK  Clavier : fr
  OK  Miroir apt joignable : http://archive.ubuntu.com/ubuntu/
  OK  Dépôt git joignable : git://127.0.0.1:19418/decouverte-linux

[2/8] Mises à jour automatiques en pause
  Une mise à jour automatique est en cours : arrêt propre demandé, patience.
  Verrou dpkg occupé, j'attends qu'il se libère (0 s sur 600 au plus)...
  Verrou dpkg occupé, j'attends qu'il se libère (30 s sur 600 au plus)...
  Verrou dpkg occupé, j'attends qu'il se libère (60 s sur 600 au plus)...
  OK  Aucune mise à jour en cours, dpkg est en état.

[3/8] Index des paquets
  OK  Index des paquets à jour.

[4/8] Outils de base (git, ansible-core)
  OK  git version 2.53.0, ansible-core 2.20.1

[5/8] Récupération du dépôt
  OK  Dépôt en place dans /opt/decouverte (commit 5795862).

[6/8] Configuration de la machine (quelques minutes)
  OK  Configuration appliquée (changed=19).

[7/8] Nettoyage
  OK  Fichiers temporaires supprimés, dépôt et journal réservés à root.

[8/8] Vérification
  OK  30 contrôles passés.

================ BILAN ================
OK  système
OK  paquets
OK  comptes
OK  gameshell
Ansible : localhost                  : ok=23   changed=19   unreachable=0    failed=0    skipped=1    rescued=0    ignored=0   
Commit : 5795862    Durée : 1 min 51 s

BILAN : OK. La machine est prête. Ferme ta session, le stagiaire ouvre la session « stagiaire ».
```
