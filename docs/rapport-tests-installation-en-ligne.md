# Rapport de tests

Rapport écrit par `tests/run-all.sh`. Toutes les sorties ci-dessous sont réelles.

| | |
|---|---|
| Date | 2026-11-28 15:37:42 CET |
| ISO de référence | `xubuntu-26.04.1-desktop-amd64.iso` |
| SHA256 de l'ISO | `0cd5160f72ae6b7a26be7a29248b60cbd579b9e6aa8fbd274e95264da0ade43d` |
| `media-info` de la cible | Xubuntu 26.04.1 LTS "Resolute Raccoon" - Release amd64 (20260826.1) |
| Base de test | installation à la main par l'installeur graphique, avec réseau (mises à jour et paquets de langue installés) |
| Commit | `8a2dd6c` (arbre de travail identique au commit : non) |
| Tests demandés | T10 T9 T1 T2 T3 T5 T6 TA |
| Durée du bootstrap (T1) | 39 s |
| Durée du second passage (T2) | 20 s |
| Durée du cycle | 514 s |
| Résultat | 51 OK, 0 KO |

## Résultats

| Test | Résultat | Détail |
|---|---|---|
| T10 | OK | bash -n : 43 scripts sans erreur de syntaxe |
| T10 | OK | python3 -m py_compile : scripts Python sans erreur de syntaxe |
| T10 | OK | niveaux du CTF : énoncés de 6 lignes au plus, trois indices, une commande dans le troisième |
| T10 | OK | mémo : les trois formes sont à jour avec leur source, lignes de 79 caractères au plus |
| T10 | OK | typographie : ni tiret cadratin ni flèche Unicode dans les textes |
| T10 | OK | shellcheck : aucun avertissement |
| T10 | OK | ansible.cfg ne fixe aucun inventaire |
| T10 | OK | ansible-playbook --syntax-check |
| T10 | OK | ansible-lint : aucun avertissement |
| T9 | OK | mauvais OS simulé : refus propre (code 1, message « Système non prévu ») |
| T9 | OK | disque insuffisant simulé : refus propre (code 1, message « Espace disque libre insuffisant ») |
| T9 | OK | ni réseau ni bundle : refus propre (code 1, message « Miroir apt injoignable ») |
| T9 | OK | lancement sans sudo : refus propre (code 2, message « doit être lancé en root ») |
| T9 | OK | téléchargement tronqué (6 coupures, dont 5 dans la dernière ligne) : rien n'est exécuté |
| T9 | OK | option inconnue : refus propre (code 2, message « Option inconnue ») |
| T9 | OK | après ces refus, la cible est intacte (ni dépôt, ni compte, ni git, ni ansible) |
| T1 | OK | code de retour 0, bilan vert, durée 0 min 39 s |
| T1 | OK | le commit installé sur la cible est celui servi par le cycle |
| T1 | OK | objectif de durée tenu : 39 s pour 300 s au plus |
| T2 | OK | code de retour 0, bilan vert, durée 20 s |
| T2 | OK | Ansible n'a rien modifié (changed=0) |
| T2 | OK | codes et progression inchangés (même empreinte de /var/lib/decouverte) |
| T3 | OK | mission, indice, valider et progression : 18 contrôles passés (cas d'erreur compris) |
| T4 | OK | avant résolution : les codes n'apparaissent qu'aux 4 emplacements prévus |
| T3 | OK | les 8 missions sont résolues avec les seules commandes de l'indice 3 : progression 8 sur 8 |
| T3 | OK | après la mission 8, mission affiche le diplôme au prénom du stagiaire |
| T3 | OK | mission 7 dans un terminal de 80 colonnes : la commande de l'indice montre le code en entier |
| T4 | OK | après résolution : les codes n'apparaissent qu'aux 5 emplacements prévus |
| T5 | OK | la cible a bien redémarré (identifiant de démarrage différent) |
| T5 | OK | après redémarrage : mêmes services, mêmes processus, mêmes fichiers, progression conservée |
| T5 | OK | après redémarrage, le service balise est de nouveau arrêté et ne publie plus rien |
| T5 | OK | après redémarrage, decouverte-admin verifier ne signale aucun KO |
| T5 | OK | trois missions abîmées sont détectées par verifier, puis remises en place par le moteur, sans changer les codes |
| T5 | OK | decouverte-admin reset : nouveaux codes et progression à zéro |
| T5 | OK | après remise à zéro, les 8 missions sont de nouveau résolues par les indices |
| TA | OK | à l'ouverture d'un terminal : bannière au prénom, puis 5 lignes (Tab, flèche haut, Ctrl+C, aide, gameshell, mission) |
| TA | OK | aide affiche le mémo, les touches AZERTY et les gadgets avec un exemple |
| TA | OK | mémo et LISEZ-MOI chez le stagiaire, les 9 commandes de la liste des gadgets sont installées |
| TA | OK | paquet optionnel introuvable : bilan vert, code 0, et le paquet manquant est nommé dans le bilan |
| TA | OK | prénom « Zoé-Lou d'Arc » : bilan vert, et l'accueil du terminal l'affiche tel quel |
| T6 | OK | première partie jouée sans blocage par la commande gameshell |
| T6 | OK | le jeu démarre en français |
| T6 | OK | la première mission s'affiche |
| T6 | OK | la mission 1 est validée |
| T6 | OK | à la sortie, la sauvegarde existe et le dossier de travail du jeu est retiré |
| T6 | OK | la commande gameshell reprend la sauvegarde, sur la mission 2 |
| T6 | OK | la mission 2 s'affiche après reprise |
| T6 | OK | dans une fenêtre de 24 lignes, l'énoncé s'affiche page par page et la touche q rend la main |
| T6 | OK | après une coupure brutale, le jeu repart sur la mission 2 et ne laisse aucun dossier de travail |
| T6 | OK | les 44 missions de GameShell v0.6.0 sont résolues par leur solution automatique sur la cible |
| T9 | OK | verrou dpkg tenu 75 s au lancement : attente annoncée puis bilan vert (113 s) |

## Sorties réelles

### T1

```text
Journée découverte Linux : préparation de la machine
Journal complet : /var/log/decouverte-bootstrap.log

[1/8] Contrôles préalables
  OK  Système : ubuntu 26.04 amd64
  OK  Espace disque libre : 15368 Mo
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-28 15:30:39
  OK  Clavier : fr
  OK  Miroir apt joignable : http://fr.archive.ubuntu.com/ubuntu/
  OK  Dépôt git joignable : git://127.0.0.1:19418/decouverte-linux

[2/8] Mises à jour automatiques en pause
  OK  Aucune mise à jour en cours, dpkg est en état.

[3/8] Index des paquets
  OK  Index des paquets à jour.

[4/8] Outils de base (git, ansible-core)
  OK  git version 2.53.0, ansible-core 2.20.1

[5/8] Récupération du dépôt
  OK  Dépôt en place dans /opt/decouverte (commit a05f95c).

[6/8] Configuration de la machine (quelques minutes)
  OK  Configuration appliquée (changed=30).

[7/8] Nettoyage
  OK  Fichiers temporaires supprimés, dépôt et journal réservés à root.

[8/8] Vérification
  OK  51 contrôles passés.

================ BILAN ================
OK  système
OK  paquets
OK  comptes
OK  gameshell
OK  ctf
OK  mémo
Ansible : localhost                  : ok=36   changed=30   unreachable=0    failed=0    skipped=1    rescued=0    ignored=0   
Commit : a05f95c    Durée : 0 min 38 s

BILAN : OK. La machine est prête. Ferme ta session, le stagiaire ouvre la session « stagiaire ».
```

### T10

```text
Scripts contrôlés : 43
  bootstrap.sh
  ctf/niveaux/01-cachette/installer.sh
  ctf/niveaux/01-cachette/verifier.sh
  ctf/niveaux/02-labyrinthe/installer.sh
  ctf/niveaux/02-labyrinthe/verifier.sh
  ctf/niveaux/03-journal/installer.sh
  ctf/niveaux/03-journal/verifier.sh
  ctf/niveaux/04-comptage/verifier.sh
  ctf/niveaux/05-coffre/installer.sh
  ctf/niveaux/05-coffre/verifier.sh
  ctf/niveaux/06-balise/installer.sh
  ctf/niveaux/06-balise/verifier.sh
  ctf/niveaux/07-espion/installer.sh
  ctf/niveaux/07-espion/verifier.sh
  ctf/niveaux/08-vitrine/installer.sh
  ctf/niveaux/08-vitrine/verifier.sh
  roles/base/files/decouverte-admin
  roles/base/files/verif-base.sh
  roles/comptes/files/verif-comptes.sh
  roles/ctf/files/ctf-commun.sh
  roles/ctf/files/decouverte-ctf
  roles/ctf/files/indice
  roles/ctf/files/mission
  roles/ctf/files/progression
  roles/ctf/files/valider
  roles/ctf/files/verif-ctf.sh
  roles/gameshell/files/gameshell
  roles/gameshell/files/verif-gameshell.sh
  roles/memo/files/accueil.sh
  roles/memo/files/aide
  roles/memo/files/verif-memo.sh
  tests/accueil/fichiers-du-stagiaire.sh
  tests/ctf-mecanique.sh
  tests/lib.sh
  tests/run-all.sh
  tests/solve.sh
  tests/t01-bootstrap.sh
  tests/t03-ctf.sh
  tests/t06-gameshell.sh
  tests/t09-prealables.sh
  tests/t10-qualite.sh
  tests/ta-accueil.sh
  tools/lab-reset.sh
--- niveaux du CTF
00-entrainement : énoncé de 5 lignes, 3 indices, 1 commande(s) dans l'indice 3
01-cachette : énoncé de 6 lignes, 3 indices, 2 commande(s) dans l'indice 3
02-labyrinthe : énoncé de 5 lignes, 3 indices, 3 commande(s) dans l'indice 3
03-journal : énoncé de 5 lignes, 3 indices, 1 commande(s) dans l'indice 3
04-comptage : énoncé de 5 lignes, 3 indices, 1 commande(s) dans l'indice 3
05-coffre : énoncé de 5 lignes, 3 indices, 1 commande(s) dans l'indice 3
06-balise : énoncé de 5 lignes, 3 indices, 2 commande(s) dans l'indice 3
07-espion : énoncé de 5 lignes, 3 indices, 1 commande(s) dans l'indice 3
08-vitrine : énoncé de 5 lignes, 3 indices, 1 commande(s) dans l'indice 3
--- mémo
--- typographie
rien à signaler
--- shellcheck 0.11.0
--- inventaire résolu par ansible.cfg
ANSIBLE_NOCOWS(/home/ubuntu/decouverte-linux/ansible.cfg) = True
CONFIG_FILE() = /home/ubuntu/decouverte-linux/ansible.cfg
DEFAULT_LOCAL_TMP(env: ANSIBLE_LOCAL_TEMP) = /home/ubuntu/decouverte-linux/dist/rapports/20261128-152908/.ansible/ansible-local-329797d2oflyvr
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

Passed: 0 failure(s), 0 warning(s) in 11 files processed of 29 encountered. Last profile that met the validation criteria was 'production'.
```

### T2

```text
Journée découverte Linux : préparation de la machine
Journal complet : /var/log/decouverte-bootstrap.log

[1/8] Contrôles préalables
  OK  Système : ubuntu 26.04 amd64
  OK  Espace disque libre : 15222 Mo
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-28 15:31:18
  OK  Clavier : fr
  OK  Miroir apt joignable : http://fr.archive.ubuntu.com/ubuntu/
  OK  Dépôt git joignable : git://127.0.0.1:19418/decouverte-linux

[2/8] Mises à jour automatiques en pause
  OK  Aucune mise à jour en cours, dpkg est en état.

[3/8] Index des paquets
  OK  Index des paquets à jour.

[4/8] Outils de base (git, ansible-core)
  OK  git version 2.53.0, ansible-core 2.20.1

[5/8] Récupération du dépôt
  OK  Dépôt en place dans /opt/decouverte (commit a05f95c).

[6/8] Configuration de la machine (quelques minutes)
  OK  Configuration appliquée (changed=0).

[7/8] Nettoyage
  OK  Fichiers temporaires supprimés, dépôt et journal réservés à root.

[8/8] Vérification
  OK  51 contrôles passés.

================ BILAN ================
OK  système
OK  paquets
OK  comptes
OK  gameshell
OK  ctf
OK  mémo
Ansible : localhost                  : ok=35   changed=0    unreachable=0    failed=0    skipped=2    rescued=0    ignored=0   
Commit : a05f95c    Durée : 0 min 19 s

BILAN : OK. La machine est prête. Ferme ta session, le stagiaire ouvre la session « stagiaire ».
```

### T3-mecanique

```text
OK  le jeu commence à l'entraînement
OK  mission affiche l'entraînement et son code
OK  progression affiche 0 sur 8
OK  valider sans code : message clair
OK  valider avec un mauvais code : message clair
OK  valider avec des caractères interdits : message clair
OK  un mauvais code ne fait pas avancer
OK  premier indice
OK  deuxième indice
OK  troisième indice, avec la commande exacte
OK  un quatrième appel redonne le troisième indice
OK  le compteur d'indices s'arrête à 3
OK  valider ignore la casse et les espaces autour
OK  le bon code fait passer à la mission 1
OK  le compteur d'indices repart de zéro
OK  valider avec le code d'un niveau déjà validé : message clair
OK  valider accepte des espaces à la place des tirets (et refuse ce mauvais code)
OK  mission affiche la mission 1
MECANIQUE : OK
```

### T3-resolution

```text
--  mission 0 (00-entrainement) : déjà validée
=== mission 1 (01-cachette) : commandes de l'indice 3
    $ cd
    $ cat missions/01-cachette/.tresor.txt
    | Bien vu ! Le code de la mission 1 est : <code masqué>
OK  mission 1 : code trouvé puis validé
=== mission 2 (02-labyrinthe) : commandes de l'indice 3
    $ cd
    $ find missions/02-labyrinthe -name tresor.txt
    $ cat $(find missions/02-labyrinthe -name tresor.txt)
    | missions/02-labyrinthe/salle-3/couloir-a/porte-6/tresor.txt
    | Tu as trouve le tresor du labyrinthe ! Le code de la mission 2 est : <code masqué>
OK  mission 2 : code trouvé puis validé
=== mission 3 (03-journal) : commandes de l'indice 3
    $ grep ALERTE /var/log/decouverte/serveur.log
    | 2026-12-01 23:30:36 ALERTE connexion de l'ancien administrateur. Il a laisse ce code : <code masqué>
OK  mission 3 : code trouvé puis validé
=== mission 4 (04-comptage) : commandes de l'indice 3
    $ grep ERREUR /var/log/decouverte/serveur.log | wc -l
    | 347
OK  mission 4 : code trouvé puis validé
=== mission 5 (05-coffre) : commandes de l'indice 3
    $ sudo cat /srv/coffre/code-secret.txt
    | Coffre ouvert ! Le code de la mission 5 est : <code masqué>
OK  mission 5 : code trouvé puis validé
=== mission 6 (06-balise) : commandes de l'indice 3
    $ sudo systemctl start balise
    $ cat /run/balise/code.txt
    | Balise allumee. Le code de la mission 6 est : <code masqué>
OK  mission 6 : code trouvé puis validé
=== mission 7 (07-espion) : commandes de l'indice 3
    $ ps aux | grep espion
    | espion      4710  0.0  0.1  10272  4160 ?        Ss   15:31   0:00 bash /usr/local/lib/decouverte/espion --code-secret=<code masqué>
    | espion      4735  0.0  0.1  17784  7864 ?        S    15:31   0:00 sleep 3600
    | stagiai+   10044  0.0  0.0  10272  3944 ?        S    15:32   0:00 bash -c ps aux | grep espion
    | stagiai+   10046  0.0  0.0   9256  2664 ?        S    15:32   0:00 grep espion
OK  mission 7 : code trouvé puis validé
=== mission 8 (08-vitrine) : commandes de l'indice 3
    $ curl http://localhost:8080
    | <body>
    | <h1>La vitrine de l'ancien administrateur</h1>
    | <p>Bravo : tu sais lire une page web depuis le terminal.</p>
    | <p>Le code de la mission 8 est : <code masqué></p>
    | </body>
    | </html>
OK  mission 8 : code trouvé puis validé
Progression : [########] 8 sur 8
```

### T3-terminal-80-colonnes

```text

  Bonjour Alex ! Bienvenue dans le terminal de ta machine Linux.

  Tab           complète ce que tu es en train de taper
  Flèche haut   rappelle la commande précédente
  Ctrl+C        arrête une commande qui ne répond plus
  aide          affiche le mémo des commandes
  gameshell     lance le jeu du matin        mission   lance la chasse aux codes

stagiaire@cible:~$ 
[pilote] taper : ps aux | grep espion
ps aux | grep espion
espion      4710  0.0  0.1  10272  4160 ?        Ss   15:31   0:00 bash /usr/local/lib/decouverte/espion --code-secret=<code masqué>
espion      4735  0.0  0.1  17784  7864 ?        S    15:31   0:00 sleep 3600
root       10278  0.0  0.1  15068  6536 ?        Ss   15:32   0:00 sudo su - stagiaire -c PILOTE_COLONNES=80 python3 /tmp/decouverte-tests/pilote-pty.py /home/stagiaire /tmp/decouverte-tests/espion.scenario -- bash
root       10280  0.0  0.1  13696  5772 ?        S    15:32   0:00 su - stagiaire -c PILOTE_COLONNES=80 python3 /tmp/decouverte-tests/pilote-pty.py /home/stagiaire /tmp/decouverte-tests/espion.scenario -- bash
stagiai+   10282 16.6  0.3  22936 12428 ?        Ss   15:32   0:00 python3 /tmp/decouverte-tests/pilote-pty.py /home/stagiaire /tmp/decouverte-tests/espion.scenario -- bash
stagiai+   10308  0.0  0.0   9256  2636 pts/0    S+   15:32   0:00 grep --color=auto espion
stagiaire@cible:~$ 
[pilote] taper : exit
exit
exit
```

### T4-après

```text
Codes cherchés : 7 (niveaux 1 2 3 5 6 7 8 )
--- emplacements prévus par les niveaux
1 fichier:/home/stagiaire/missions/01-cachette/.tresor.txt
2 sous:/home/stagiaire/missions/02-labyrinthe
3 fichier:/var/log/decouverte/serveur.log
6 fichier:/run/balise/code.txt
7 processus
--- endroits où un code a été trouvé
1 fichier:/home/stagiaire/missions/01-cachette/.tresor.txt
2 fichier:/home/stagiaire/missions/02-labyrinthe/salle-3/couloir-a/porte-6/tresor.txt
3 fichier:/var/log/decouverte/serveur.log
6 fichier:/run/balise/code.txt
7 processus:ligne de commande (bash)
FIN
```

### T4-avant

```text
Codes cherchés : 7 (niveaux 1 2 3 5 6 7 8 )
--- emplacements prévus par les niveaux
1 fichier:/home/stagiaire/missions/01-cachette/.tresor.txt
2 sous:/home/stagiaire/missions/02-labyrinthe
3 fichier:/var/log/decouverte/serveur.log
7 processus
--- endroits où un code a été trouvé
1 fichier:/home/stagiaire/missions/01-cachette/.tresor.txt
2 fichier:/home/stagiaire/missions/02-labyrinthe/salle-3/couloir-a/porte-6/tresor.txt
3 fichier:/var/log/decouverte/serveur.log
7 processus:ligne de commande (bash)
FIN
```

### T5-redemarrage

```text
--- avant le redémarrage
espion.service actif=active lance_au_demarrage=enabled
vitrine.service actif=active lance_au_demarrage=enabled
apt-daily.timer actif=inactive lance_au_demarrage=disabled
apt-daily-upgrade.timer actif=inactive lance_au_demarrage=disabled
processus espion : 1
port 8080 : 200
fichiers : 00b5af49ce9020e5bb7b436a2fa18bf4c65883adf3350560fc0823e9bdb51cab
groupes de stagiaire : stagiaire adm
--- après le redémarrage
espion.service actif=active lance_au_demarrage=enabled
vitrine.service actif=active lance_au_demarrage=enabled
apt-daily.timer actif=inactive lance_au_demarrage=disabled
apt-daily-upgrade.timer actif=inactive lance_au_demarrage=disabled
processus espion : 1
port 8080 : 200
fichiers : 00b5af49ce9020e5bb7b436a2fa18bf4c65883adf3350560fc0823e9bdb51cab
groupes de stagiaire : stagiaire adm
--- service balise après le redémarrage (attendu : inactive)
inactive
ls: impossible d'accéder à '/run/balise' : Aucun fichier ou répertoire de ce type
--- decouverte-admin verifier
OK  système : la locale fr_FR.UTF-8 existe
OK  système : les mises à jour automatiques d'apt sont coupées (apt-daily)
OK  système : les mises à jour automatiques d'apt sont coupées (apt-daily-upgrade)
OK  système : le dépôt /opt/decouverte est réservé à root
OK  système : le journal du bootstrap est réservé à root
OK  système : le répertoire des secrets est réservé à root
OK  système : aucun fichier temporaire d'Ansible ne reste
OK  paquets : la liste des paquets requis est en place
OK  paquets : le paquet language-pack-fr est installé
OK  paquets : le paquet curl est installé
OK  paquets : le paquet gettext est installé
OK  paquets : le paquet man-db est installé
OK  paquets : le paquet procps est installé
OK  paquets : le paquet psmisc est installé
OK  paquets : le paquet nano est installé
OK  paquets : le paquet tree est installé
OK  paquets : le paquet ncal est installé
OK  paquets : le paquet x11-apps est installé
OK  paquets : le paquet wget est installé
OK  paquets : le paquet gcc est installé
OK  paquets : le paquet libc6-dev est installé
OK  comptes : le compte stagiaire existe
OK  comptes : son shell est bash
OK  comptes : son mot de passe est posé
OK  comptes : il est membre du groupe adm
OK  comptes : son appartenance au groupe sudo correspond à son grade
OK  comptes : son répertoire de progression lui appartient
OK  gameshell : l'archive du jeu est présente et intacte (empreinte de la version figée)
OK  gameshell : la licence et la notice du jeu sont installées
OK  gameshell : la commande gameshell est installée
OK  gameshell : un compilateur C est présent (missions sur les processus)
OK  ctf : les commandes mission, indice, valider et progression sont installées
OK  ctf : le moteur du jeu est réservé à root
OK  ctf : les codes en clair sont réservés à root
OK  ctf : les empreintes des codes sont en place
OK  ctf : les règles sudo des missions sont valides et réservées à root
OK  ctf : la progression du stagiaire est en place
OK  ctf : niveau 0 (entrainement) : matériel en place et empreinte cohérente
OK  ctf : niveau 1 (cachette) : matériel en place et empreinte cohérente
OK  ctf : niveau 2 (labyrinthe) : matériel en place et empreinte cohérente
OK  ctf : niveau 3 (journal) : matériel en place et empreinte cohérente
OK  ctf : niveau 4 (comptage) : matériel en place et empreinte cohérente
OK  ctf : niveau 5 (coffre) : matériel en place et empreinte cohérente
OK  ctf : niveau 6 (balise) : matériel en place et empreinte cohérente
OK  ctf : niveau 7 (espion) : matériel en place et empreinte cohérente
OK  ctf : niveau 8 (vitrine) : matériel en place et empreinte cohérente
OK  mémo : le mémo des commandes est installé
OK  mémo : la commande aide est installée
OK  mémo : le mémo est dans le dossier du stagiaire
OK  mémo : le fichier LISEZ-MOI est dans le dossier du stagiaire
OK  mémo : le message d'accueil des terminaux est en place
BILAN : 51 OK, 0 KO
```

### T5-reparation

```text
--- decouverte-admin verifier, missions abîmées
KO  ctf : niveau 1 (cachette) : matériel en place et empreinte cohérente
KO  ctf : niveau 5 (coffre) : matériel en place et empreinte cohérente
KO  ctf : niveau 7 (espion) : matériel en place et empreinte cohérente
BILAN : 48 OK, 3 KO
--- decouverte-ctf installer
MODIFIE
--- decouverte-admin verifier, après remise en place
BILAN : 51 OK, 0 KO
```

### T5-reset

```text
OK  Jeu remis à zéro : nouveaux codes, missions refaites, progression effacée.
    Le stagiaire repart de l'entraînement en tapant : mission
```

### T5-resolution

```text
=== mission 0 (00-entrainement) : commandes de l'indice 3
    $ valider <code masqué>
    | Sous Linux, un fichier dont le nom commence par un point est caché.
    | Nouvelle commande :   ls -a   affiche tous les fichiers d'un dossier, même les cachés.
    | Pour lire un fichier :   cat suivi du nom du fichier.
    | Pour entrer dans le dossier :   cd missions/01-cachette
    | Si tu te perds, tape cd tout seul : tu reviens chez toi.
    | Un coup de pouce ? Tape : indice     Tu as le code ? Tape : valider LE-CODE
OK  mission 0 : validée par la commande de l'indice elle-même
=== mission 1 (01-cachette) : commandes de l'indice 3
    $ cd
    $ cat missions/01-cachette/.tresor.txt
    | Bien vu ! Le code de la mission 1 est : <code masqué>
OK  mission 1 : code trouvé puis validé
=== mission 2 (02-labyrinthe) : commandes de l'indice 3
    $ cd
    $ find missions/02-labyrinthe -name tresor.txt
    $ cat $(find missions/02-labyrinthe -name tresor.txt)
    | missions/02-labyrinthe/salle-4/couloir-d/porte-8/tresor.txt
    | Tu as trouve le tresor du labyrinthe ! Le code de la mission 2 est : <code masqué>
OK  mission 2 : code trouvé puis validé
=== mission 3 (03-journal) : commandes de l'indice 3
    $ grep ALERTE /var/log/decouverte/serveur.log
    | 2026-12-01 12:03:14 ALERTE connexion de l'ancien administrateur. Il a laisse ce code : <code masqué>
OK  mission 3 : code trouvé puis validé
=== mission 4 (04-comptage) : commandes de l'indice 3
    $ grep ERREUR /var/log/decouverte/serveur.log | wc -l
    | 347
OK  mission 4 : code trouvé puis validé
=== mission 5 (05-coffre) : commandes de l'indice 3
    $ sudo cat /srv/coffre/code-secret.txt
    | Coffre ouvert ! Le code de la mission 5 est : <code masqué>
OK  mission 5 : code trouvé puis validé
=== mission 6 (06-balise) : commandes de l'indice 3
    $ sudo systemctl start balise
    $ cat /run/balise/code.txt
    | Balise allumee. Le code de la mission 6 est : <code masqué>
OK  mission 6 : code trouvé puis validé
=== mission 7 (07-espion) : commandes de l'indice 3
    $ ps aux | grep espion
    | espion      4430  0.0  0.1  10272  4172 ?        Ss   15:33   0:00 bash /usr/local/lib/decouverte/espion --code-secret=<code masqué>
    | espion      4453  0.0  0.2  17784  8048 ?        S    15:33   0:00 sleep 3600
    | stagiai+    5178  0.0  0.0  10272  3864 ?        S    15:33   0:00 bash -c ps aux | grep espion
    | stagiai+    5180  0.0  0.0   9256  2596 ?        S    15:33   0:00 grep espion
OK  mission 7 : code trouvé puis validé
=== mission 8 (08-vitrine) : commandes de l'indice 3
    $ curl http://localhost:8080
    | <body>
    | <h1>La vitrine de l'ancien administrateur</h1>
    | <p>Bravo : tu sais lire une page web depuis le terminal.</p>
    | <p>Le code de la mission 8 est : <code masqué></p>
    | </body>
    | </html>
OK  mission 8 : code trouvé puis validé
Progression : [########] 8 sur 8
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

 /&\/\_..------------------------------------------------------------------------------------------------------------------------------._/\/&\
(     _||                                                                                                                             ||_     )
 \_/\/ ||   Objectif                                                                                                                  || \/\_/
       ||   ========                                                                                                                  ||
       ||                                                                                                                             ||
       ||   Allez dans la cave du château.                                                                                            ||
       ||                                                                                                                             ||
       ||                                                                                                                             ||
       ||   Objectif secondaire                                                                                                       ||
       ||   -------------------                                                                                                       ||
       ||                                                                                                                             ||
       ||   Apprenez à faire la différence entre ``cd -`` et ``cd ..``.                                                               ||
       ||                                                                                                                             ||
       ||                                                                                                                             ||
       ||   Commandes utiles                                                                                                          ||
       ||   ================                                                                                                          ||
       ||                                                                                                                             ||
       ||   cd -                                                                                                                      ||
       ||     Retourne dans le lieu précédent.                                                                                        ||
       ||                                                                                                                             ||
       ||   cd ..                                                                                                                     ||
       ||     Se déplace dans le répertoire parent (le lieu qui se trouve "avant" le lieu actuel dans la liste donnée par ``pwd``).   ||
       ||                                                                                                                             ||
       ||   pwd                                                                                                                       ||
       ||     Affiche la position actuelle.                                                                                           ||
       ||                                                                                                                             ||
 /&\/\_|-------------------------------------------------------------------------------------------------------------------------------|_/\/&\
(     _|                                                                                                                               |_     )
 \_/\/ `-------------------------------------------------------------------------------------------------------------------------------' \/\_/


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

### T6-fenetre-par-defaut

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

     _______________________________________________________
    /\                                                      \
(O)===)><><><><><><><><><><><><><><><><><><><><><><><><><><><)==(O)
    \/''''''''''''''''''''''''''''''''''''''''''''''''''''''/
    (                                                      (
     )  Objectif                                            )
    (   ========                                           (
     )                                                      )
    (   Allez dans la cave du château.                     (
     )                                                      )
    (                                                      (
     )  Objectif secondaire                                 )
    (   -------------------                                (
     )                                                      )
    (   Apprenez à faire la différence entre ``cd -`` et   (
     )  ``cd ..``.                                          )
    (                                                      (
     )                                                      )
    (   Commandes utiles                                   (
     )  ================                                    )
    (                                                      (
     )  cd -                                                )
[Appuyer sur la barre d'espace pour continuer, 'q' pour quitter.]
[pilote] touche : q
/home/stagiaire/gameshell/gameshell/scripts/parchment: 55: echo: echo: I/O error

[utilisez 'gsh help' pour obtenir une liste de commandes possibles]
[mission 2] $ 
[pilote] taper : gsh exit
gsh exit
exit
```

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

 /&\/\_..-----------------------------------------------------------------------------------------------------------------------------------------._/\/&\
(     _||                                                                                                                                        ||_     )
 \_/\/ ||   Bienvenue dans GameShell !                                                                                                           || \/\_/
       ||                                                                                                                                        ||
       ||   Utiliser et gérer un ordinateur avec un système d'exploitation de type Unix (comme Linux, BSD ou macOS) demande l'utilisation        ||
       ||   d'une interface en ligne de commande appelée "shell". Dans ce jeu vous allez apprendre à utiliser le shell au travers de diverses    ||
       ||   missions impliquant des tâches habituelles comme :                                                                                   ||
       ||     - créer des répertoires,                                                                                                           ||
       ||     - créer, éditer ou visualiser des fichiers,                                                                                        ||
       ||     - chercher les fichiers satisfaisant certains critères,                                                                            ||
       ||     - lancer ou arrêter des programmes,                                                                                                ||
       ||     - etc.                                                                                                                             ||
       ||                                                                                                                                        ||
       ||   Durant votre aventure il vous sera demandé de vous rendre dans des lieux, d'interagir avec des personnages, et de trouver des        ||
       ||   objets. Cependant, gardez à l'esprit que tous ces éléments du jeu font référence à des concepts standards : des répertoires, des     ||
       ||   programmes, et des fichiers (avec un contenu qui peut être aléatoire). Ainsi, par exemple :                                          ||
       ||     - "construire une hutte" signifie créer un dossier "Hutte",                                                                        ||
       ||     - "mettre la pièce dans le coffre" signifie déplacer un fichier "piece" dans un répertoire "Coffre".                               ||
       ||                                                                                                                                        ||
 /&\/\_|------------------------------------------------------------------------------------------------------------------------------------------|_/\/&\
(     _|                                                                                                                                          |_     )
 \_/\/ `------------------------------------------------------------------------------------------------------------------------------------------' \/\_/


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

 /&\/\_..-------------------------------------------------------------------------------------------------------------------------------------._/\/&\
(     _||                                                                                                                                    ||_     )
 \_/\/ ||   Objectif                                                                                                                         || \/\_/
       ||   ========                                                                                                                         ||
       ||                                                                                                                                    ||
       ||   Allez tout en haut du donjon.                                                                                                    ||
       ||                                                                                                                                    ||
       ||                                                                                                                                    ||
       ||   Commandes utiles                                                                                                                 ||
       ||   ================                                                                                                                 ||
       ||                                                                                                                                    ||
       ||   cd LIEU                                                                                                                          ||
       ||     Se déplace vers le lieu donné.                                                                                                 ||
       ||     Note : ``cd`` est une abréviation pour "change directory".                                                                     ||
       ||                                                                                                                                    ||
       ||   ls                                                                                                                               ||
       ||     Liste les lieux accessibles depuis la position actuelle.                                                                       ||
       ||     Note : ``ls`` est une abréviation pour "liste".                                                                                ||
       ||                                                                                                                                    ||
       ||   pwd                                                                                                                              ||
       ||     Affiche la position actuelle.                                                                                                  ||
       ||     Note : ``pwd`` est une abréviation pour "print working directory".                                                             ||
       ||                                                                                                                                    ||
       ||   gsh check                                                                                                                        ||
       ||     Vérifie si l'objectif de la mission a été atteint.                                                                             ||
       ||                                                                                                                                    ||
       ||   gsh reset                                                                                                                        ||
       ||     Ré-initialise la mission au début.                                                                                             ||
       ||                                                                                                                                    ||
       ||                                                                                                                                    ||
       ||   Remarque                                                                                                                         ||
       ||   --------                                                                                                                         ||
       ||                                                                                                                                    ||
       ||   Les termes apparaissant en MAJUSCULES dans les commandes sont des méta-variables : vous devez les remplacer par des valeurs      ||
       ||   (chaines de caractères) appropriées.                                                                                             ||
       ||                                                                                                                                    ||
       ||   La plupart des systèmes de fichiers différencient les caractères majuscules et minuscules. Faites attention à utiliser le bon    ||
       ||   chemin.                                                                                                                          ||
       ||                                                                                                                                    ||
 /&\/\_|--------------------------------------------------------------------------------------------------------------------------------------|_/\/&\
(     _|                                                                                                                                      |_     )
 \_/\/ `--------------------------------------------------------------------------------------------------------------------------------------' \/\_/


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
  OK  Horloge système : 2026-11-28 15:29:26
  OK  Clavier : fr
  OK  Miroir apt joignable : http://fr.archive.ubuntu.com/ubuntu/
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
  OK  Espace disque libre : 15368 Mo
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-28 15:29:25
  OK  Clavier : fr
  OK  Miroir apt joignable : http://fr.archive.ubuntu.com/ubuntu/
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
  OK  Espace disque libre : 15368 Mo
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-28 15:29:56
  OK  Clavier : fr
  KO  Miroir apt injoignable : http://fr.archive.ubuntu.com/ubuntu/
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
--- coupure à l'octet 6000 sur 22969
bash: ligne 192: fin de fichier (EOF) prématurée lors de la recherche du « ' » correspondant
--- coupure à l'octet 22939 sur 22969
bash: ligne 636: erreur de syntaxe : fin de fichier prématurée pour la commande « { » à la ligne 635
--- coupure à l'octet 22949 sur 22969
bash: ligne 636: erreur de syntaxe : fin de fichier prématurée pour la commande « { » à la ligne 635
--- coupure à l'octet 22957 sur 22969
bash: ligne 636: erreur de syntaxe : fin de fichier prématurée pour la commande « { » à la ligne 635
--- coupure à l'octet 22963 sur 22969
bash: ligne 635: fin de fichier (EOF) prématurée lors de la recherche du « " » correspondant
--- coupure à l'octet 22967 sur 22969
bash: ligne 636: erreur de syntaxe : fin de fichier prématurée pour la commande « { » à la ligne 635
```

### T9-verrou

```text
Journée découverte Linux : préparation de la machine
Journal complet : /var/log/decouverte-bootstrap.log

[1/8] Contrôles préalables
  OK  Système : ubuntu 26.04 amd64
  OK  Espace disque libre : 15368 Mo
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-28 15:35:48
  OK  Clavier : fr
  OK  Miroir apt joignable : http://fr.archive.ubuntu.com/ubuntu/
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
  OK  Dépôt en place dans /opt/decouverte (commit a05f95c).

[6/8] Configuration de la machine (quelques minutes)
  OK  Configuration appliquée (changed=30).

[7/8] Nettoyage
  OK  Fichiers temporaires supprimés, dépôt et journal réservés à root.

[8/8] Vérification
  OK  51 contrôles passés.

================ BILAN ================
OK  système
OK  paquets
OK  comptes
OK  gameshell
OK  ctf
OK  mémo
Ansible : localhost                  : ok=36   changed=30   unreachable=0    failed=0    skipped=1    rescued=0    ignored=0   
Commit : a05f95c    Durée : 1 min 54 s

BILAN : OK. La machine est prête. Ferme ta session, le stagiaire ouvre la session « stagiaire ».
```

### TA-fichiers

```text
OK le mémo du dossier personnel est celui qu'affiche aide
OK LISEZ-MOI.txt présente gameshell et mission
         \  (oo)\_______
            (__)\       )\/\
                ||----w |
                ||     ||
 _     _                  
| |   (_)_ __  _   ___  __
| |   | | '_ \| | | \ \/ /
OK commande cowsay
OK commande sl
OK commande cmatrix
OK commande figlet
OK commande lolcat
OK commande fortune
OK commande htop
OK commande tree
OK commande curl
paquets optionnels absents : 
```

### TA-optionnel-absent

```text
Journée découverte Linux : préparation de la machine
Journal complet : /var/log/decouverte-bootstrap.log

[1/8] Contrôles préalables
  OK  Système : ubuntu 26.04 amd64
  OK  Espace disque libre : 15222 Mo
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-28 15:33:18
  OK  Clavier : fr
  OK  Miroir apt joignable : http://fr.archive.ubuntu.com/ubuntu/
  OK  Dépôt git joignable : git://127.0.0.1:19418/decouverte-linux

[2/8] Mises à jour automatiques en pause
  OK  Aucune mise à jour en cours, dpkg est en état.

[3/8] Index des paquets
  OK  Index des paquets à jour.

[4/8] Outils de base (git, ansible-core)
  OK  git version 2.53.0, ansible-core 2.20.1

[5/8] Récupération du dépôt
  OK  Dépôt en place dans /opt/decouverte (commit a05f95c).

[6/8] Configuration de la machine (quelques minutes)
  OK  Configuration appliquée (changed=1).

[7/8] Nettoyage
  OK  Fichiers temporaires supprimés, dépôt et journal réservés à root.

[8/8] Vérification
  OK  51 contrôles passés.

================ BILAN ================
OK  système
OK  paquets
OK  comptes
OK  gameshell
OK  ctf
OK  mémo
!!  paquets optionnels non installés : decouverte-paquet-inexistant 
Ansible : localhost                  : ok=35   changed=1    unreachable=0    failed=0    skipped=2    rescued=1    ignored=0   
Commit : a05f95c    Durée : 0 min 24 s

BILAN : OK. La machine est prête. Ferme ta session, le stagiaire ouvre la session « stagiaire ».
```

### TA-prenom-compose

```text
Journée découverte Linux : préparation de la machine
Journal complet : /var/log/decouverte-bootstrap.log

[1/8] Contrôles préalables
  OK  Système : ubuntu 26.04 amd64
  OK  Espace disque libre : 15222 Mo
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-28 15:33:42
  OK  Clavier : fr
  OK  Miroir apt joignable : http://fr.archive.ubuntu.com/ubuntu/
  OK  Dépôt git joignable : git://127.0.0.1:19418/decouverte-linux

[2/8] Mises à jour automatiques en pause
  OK  Aucune mise à jour en cours, dpkg est en état.

[3/8] Index des paquets
  OK  Index des paquets à jour.

[4/8] Outils de base (git, ansible-core)
  OK  git version 2.53.0, ansible-core 2.20.1

[5/8] Récupération du dépôt
  OK  Dépôt en place dans /opt/decouverte (commit a05f95c).

[6/8] Configuration de la machine (quelques minutes)
  OK  Configuration appliquée (changed=4).

[7/8] Nettoyage
  OK  Fichiers temporaires supprimés, dépôt et journal réservés à root.

[8/8] Vérification
  OK  51 contrôles passés.

================ BILAN ================
OK  système
OK  paquets
OK  comptes
OK  gameshell
OK  ctf
OK  mémo
Ansible : localhost                  : ok=35   changed=4    unreachable=0    failed=0    skipped=2    rescued=0    ignored=0   
Commit : a05f95c    Durée : 0 min 20 s

BILAN : OK. La machine est prête. Ferme ta session, le stagiaire ouvre la session « stagiaire ».
```

### TA-prenom-retour

```text
Journée découverte Linux : préparation de la machine
Journal complet : /var/log/decouverte-bootstrap.log

[1/8] Contrôles préalables
  OK  Système : ubuntu 26.04 amd64
  OK  Espace disque libre : 15222 Mo
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-28 15:34:02
  OK  Clavier : fr
  OK  Miroir apt joignable : http://fr.archive.ubuntu.com/ubuntu/
  OK  Dépôt git joignable : git://127.0.0.1:19418/decouverte-linux

[2/8] Mises à jour automatiques en pause
  OK  Aucune mise à jour en cours, dpkg est en état.

[3/8] Index des paquets
  OK  Index des paquets à jour.

[4/8] Outils de base (git, ansible-core)
  OK  git version 2.53.0, ansible-core 2.20.1

[5/8] Récupération du dépôt
  OK  Dépôt en place dans /opt/decouverte (commit a05f95c).

[6/8] Configuration de la machine (quelques minutes)
  OK  Configuration appliquée (changed=3).

[7/8] Nettoyage
  OK  Fichiers temporaires supprimés, dépôt et journal réservés à root.

[8/8] Vérification
  OK  51 contrôles passés.

================ BILAN ================
OK  système
OK  paquets
OK  comptes
OK  gameshell
OK  ctf
OK  mémo
Ansible : localhost                  : ok=35   changed=3    unreachable=0    failed=0    skipped=2    rescued=0    ignored=0   
Commit : a05f95c    Durée : 0 min 19 s

BILAN : OK. La machine est prête. Ferme ta session, le stagiaire ouvre la session « stagiaire ».
```

### TA-terminal-prenom-compose

```text

  Bonjour Zoé-Lou d'Arc ! Bienvenue dans le terminal de ta machine Linux.

  Tab           complète ce que tu es en train de taper
  Flèche haut   rappelle la commande précédente
  Ctrl+C        arrête une commande qui ne répond plus
  aide          affiche le mémo des commandes
  gameshell     lance le jeu du matin        mission   lance la chasse aux codes

stagiaire@cible:~$ 
[pilote] taper : aide
aide
MÉMO DES COMMANDES LINUX
========================

Se déplacer
-----------
  pwd                     affiche le dossier où tu te trouves
  ls                      liste les fichiers du dossier
  ls -l                   liste avec les détails (propriétaire, droits, taille)
  ls -a                   liste aussi les fichiers cachés
  cd DOSSIER              entre dans un dossier
  cd ..                   remonte d'un cran
  cd                      revient chez toi, dans ton dossier personnel

Lire et manipuler des fichiers
------------------------------
  cat FICHIER             affiche le contenu d'un fichier
  less FICHIER            affiche un long fichier page par page (q : quitter)
  head FICHIER            affiche le début d'un fichier (tail : la fin)
  nano FICHIER            modifie un fichier (Ctrl+O enregistre, Ctrl+X quitte)
  mkdir NOM               crée un dossier
  cp ORIGINAL COPIE       copie un fichier
  mv ANCIEN NOUVEAU       déplace ou renomme un fichier
  rm FICHIER              supprime un fichier, sans corbeille : attention !

Chercher
--------
  find DOSSIER -name NOM  cherche un fichier par son nom
  grep MOT FICHIER        affiche les lignes du fichier qui contiennent MOT
  COMMANDE | grep MOT     garde seulement les lignes qui contiennent MOT
  COMMANDE | wc -l        compte les lignes affichées par la commande

Obtenir de l'aide
-----------------
  aide                    affiche ce mémo
  man COMMANDE            ouvre le manuel d'une commande (q pour quitter)
  COMMANDE --help         affiche une aide courte

Raccourcis du terminal
----------------------
  Tab                     complète ce que tu es en train de taper
  Flèche haut             rappelle la commande précédente
  Ctrl+C                  arrête la commande en cours
  Ctrl+L                  efface l'écran
  Ctrl+Maj+C              copie le texte sélectionné dans le terminal
  Ctrl+Maj+V              colle dans le terminal

Touches utiles du clavier AZERTY
--------------------------------
  | (tube)                AltGr + 6
  ~ (tilde)               AltGr + 2
  \ (barre inversée)      AltGr + 8
  / (barre)               Maj + la touche deux-points
  - (tiret)               touche 6, sans Maj
  _ (tiret bas)           touche 8, sans Maj
  > (supérieur)           Maj + la touche < (à gauche du W)
  * (étoile)              la touche à droite du ù
  $ (dollar)              la touche à droite du ^

La chasse aux codes
-------------------
  gameshell               lance le jeu du matin (gsh exit pour le quitter)
  mission                 affiche ta mission en cours
  indice                  donne un coup de pouce (trois par mission)
  valider CODE            vérifie le code que tu as trouvé
  progression             montre où tu en es
Pour s'amuser
-------------
  cowsay Bonjour          une vache qui parle
  figlet Linux            écrit en très gros
  sl                      un train traverse l'écran
  cmatrix                 la pluie de caractères du film Matrix (q pour quitter)
  fortune                 une citation au hasard, en anglais
  ls | lolcat             colorie ce qu'affiche une commande
  htop                    les processus en direct (q pour quitter)
  tree missions           dessine les dossiers en arbre

Ce mémo est aussi dans le fichier memo-commandes.txt de ton dossier personnel.

[pilote] taper : exit
stagiaire@cible:~$ exit
exit
```

### TA-terminal

```text

  Bonjour Alex ! Bienvenue dans le terminal de ta machine Linux.

  Tab           complète ce que tu es en train de taper
  Flèche haut   rappelle la commande précédente
  Ctrl+C        arrête une commande qui ne répond plus
  aide          affiche le mémo des commandes
  gameshell     lance le jeu du matin        mission   lance la chasse aux codes

stagiaire@cible:~$ 
[pilote] taper : aide
aide
MÉMO DES COMMANDES LINUX
========================

Se déplacer
-----------
  pwd                     affiche le dossier où tu te trouves
  ls                      liste les fichiers du dossier
  ls -l                   liste avec les détails (propriétaire, droits, taille)
  ls -a                   liste aussi les fichiers cachés
  cd DOSSIER              entre dans un dossier
  cd ..                   remonte d'un cran
  cd                      revient chez toi, dans ton dossier personnel

Lire et manipuler des fichiers
------------------------------
  cat FICHIER             affiche le contenu d'un fichier
  less FICHIER            affiche un long fichier page par page (q : quitter)
  head FICHIER            affiche le début d'un fichier (tail : la fin)
  nano FICHIER            modifie un fichier (Ctrl+O enregistre, Ctrl+X quitte)
  mkdir NOM               crée un dossier
  cp ORIGINAL COPIE       copie un fichier
  mv ANCIEN NOUVEAU       déplace ou renomme un fichier
  rm FICHIER              supprime un fichier, sans corbeille : attention !

Chercher
--------
  find DOSSIER -name NOM  cherche un fichier par son nom
  grep MOT FICHIER        affiche les lignes du fichier qui contiennent MOT
  COMMANDE | grep MOT     garde seulement les lignes qui contiennent MOT
  COMMANDE | wc -l        compte les lignes affichées par la commande

Obtenir de l'aide
-----------------
  aide                    affiche ce mémo
  man COMMANDE            ouvre le manuel d'une commande (q pour quitter)
  COMMANDE --help         affiche une aide courte

Raccourcis du terminal
----------------------
  Tab                     complète ce que tu es en train de taper
  Flèche haut             rappelle la commande précédente
  Ctrl+C                  arrête la commande en cours
  Ctrl+L                  efface l'écran
  Ctrl+Maj+C              copie le texte sélectionné dans le terminal
  Ctrl+Maj+V              colle dans le terminal

Touches utiles du clavier AZERTY
--------------------------------
  | (tube)                AltGr + 6
  ~ (tilde)               AltGr + 2
  \ (barre inversée)      AltGr + 8
  / (barre)               Maj + la touche deux-points
  - (tiret)               touche 6, sans Maj
  _ (tiret bas)           touche 8, sans Maj
  > (supérieur)           Maj + la touche < (à gauche du W)
  * (étoile)              la touche à droite du ù
  $ (dollar)              la touche à droite du ^

La chasse aux codes
-------------------
  gameshell               lance le jeu du matin (gsh exit pour le quitter)
  mission                 affiche ta mission en cours
  indice                  donne un coup de pouce (trois par mission)
  valider CODE            vérifie le code que tu as trouvé
  progression             montre où tu en es
Pour s'amuser
-------------
  cowsay Bonjour          une vache qui parle
  figlet Linux            écrit en très gros
  sl                      un train traverse l'écran
  cmatrix                 la pluie de caractères du film Matrix (q pour quitter)
  fortune                 une citation au hasard, en anglais
  ls | lolcat             colorie ce qu'affiche une commande
  htop                    les processus en direct (q pour quitter)
  tree missions           dessine les dossiers en arbre

Ce mémo est aussi dans le fichier memo-commandes.txt de ton dossier personnel.

[pilote] taper : exit
exit
stagiaire@cible:~$ exit
exit
```
