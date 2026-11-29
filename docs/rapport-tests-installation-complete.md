# Rapport de tests

Rapport écrit par `tests/run-all.sh`. Toutes les sorties ci-dessous sont réelles.

| | |
|---|---|
| Date | 2026-11-29 04:33:51 CET |
| ISO de référence | `xubuntu-26.04.1-desktop-amd64.iso` |
| SHA256 de l'ISO | `0cd5160f72ae6b7a26be7a29248b60cbd579b9e6aa8fbd274e95264da0ade43d` |
| `media-info` de la cible | Xubuntu 26.04.1 LTS "Resolute Raccoon" - Release amd64 (20260826.1) |
| Base de test | installation automatique complète « Xubuntu Desktop » (choix par défaut de l'installeur), sans réseau |
| Commit | `4d7c520` (arbre de travail identique au commit : oui) |
| Tests demandés | T10 T9 T1 T2 T3 T5 T6 TA TP T11 |
| Durée du bootstrap (T1) | 45 s |
| Durée du second passage (T2) | 21 s |
| Durée du cycle | 1305 s |
| Résultat | 93 OK, 0 KO |

## Résultats

| Test | Résultat | Détail |
|---|---|---|
| T10 | OK | bash -n : 46 scripts sans erreur de syntaxe |
| T10 | OK | python3 -m py_compile : scripts Python sans erreur de syntaxe |
| T10 | OK | niveaux du CTF : énoncés de 6 lignes au plus, lignes de 79 colonnes au plus, trois indices, une commande dans le troisième |
| T10 | OK | mémo : les trois formes sont à jour avec leur source, lignes de 79 caractères au plus |
| T10 | OK | typographie : ni tiret cadratin ni flèche Unicode dans les textes |
| T10 | OK | référence publiée : bootstrap.sh et les commandes de la documentation pointent tous sur « v3 » |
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
| T1 | OK | code de retour 0, bilan vert, durée 0 min 45 s |
| T1 | OK | le commit installé sur la cible est celui servi par le cycle |
| T1 | OK | objectif de durée tenu : 45 s pour 300 s au plus |
| T2 | OK | code de retour 0, bilan vert, durée 21 s |
| T2 | OK | Ansible n'a rien modifié (changed=0) |
| T2 | OK | codes et progression inchangés (même empreinte de /var/lib/decouverte) |
| T3 | OK | mission, indice, valider et progression : 20 contrôles passés (cas d'erreur compris) |
| T4 | OK | avant résolution : les codes n'apparaissent qu'aux 4 emplacements prévus |
| T3 | OK | les 8 missions sont résolues avec les seules commandes de l'indice 3 : progression 8 sur 8 |
| T3 | OK | après la mission 8, mission affiche le diplôme au prénom du stagiaire |
| T3 | OK | mission 7 dans un terminal de 80 colonnes : la commande de l'indice montre le code en entier |
| T4 | OK | après résolution : les codes n'apparaissent qu'aux 5 emplacements prévus |
| T5 | OK | la cible a bien redémarré (identifiant de démarrage différent) |
| T5 | OK | après redémarrage : mêmes services, mêmes processus, mêmes fichiers, progression conservée |
| T5 | OK | après redémarrage, le service balise est de nouveau arrêté et ne publie plus rien |
| T5 | OK | après redémarrage, decouverte-admin verifier ne signale aucun KO |
| T5 | OK | quatre missions abîmées (dossier effacé, dossier rendu illisible, service arrêté, fichier supprimé) sont détectées par verifier, puis remises en place par le moteur, sans changer les codes |
| T5 | OK | liens posés par le stagiaire vers des fichiers de root (progression, missions, mémo, LISEZ-MOI, .bashrc) : le bootstrap ne suit rien, aucun code affiché, « sudo indice » refusé, son domaine est refait |
| T5 | OK | droits retirés sur missions, dossier à la place du journal, tube à la place du niveau : etat répond, reset remet tout en place, verifier sans KO |
| T5 | OK | decouverte-admin reset : nouveaux codes, et une partie entamée (mission 1, un indice vu) revient à zéro, journal vidé |
| T5 | OK | après remise à zéro, les 8 missions sont de nouveau résolues par les indices |
| TA | OK | à l'ouverture d'un terminal : bannière au prénom, puis 5 lignes (Tab, flèche haut, Ctrl+C, aide, gameshell, mission) |
| TA | OK | aide affiche le mémo, les touches AZERTY et les gadgets avec un exemple |
| TA | OK | mémo et LISEZ-MOI chez le stagiaire, les 9 commandes de la liste des gadgets sont installées |
| TA | OK | paquet optionnel introuvable : bilan vert, code 0, et le paquet manquant est nommé dans le bilan |
| TA | OK | prénom « Zoé-Lou d'Arc » : bilan vert, et l'accueil du terminal l'affiche tel quel |
| TA | OK | clavier « us » : avertissement et correction affichés au contrôle puis rappelés dans le bilan, qui reste vert |
| TA | OK | « sudo decouverte-admin clavier » : le fichier système et l'écran de connexion passent de « us » à « fr » sans redémarrage |
| TA | OK | « sudo decouverte-admin clavier » dans un terminal : elle fait choisir de nouveau le mot de passe du tuteur, et le changement réussit |
| TA | OK | « sudo decouverte-admin clavier » sans terminal : elle donne la commande du mot de passe, et ne redemande rien quand le clavier est déjà en français |
| T6 | OK | première partie jouée sans blocage par la commande gameshell |
| T6 | OK | le jeu démarre en français |
| T6 | OK | la première mission s'affiche |
| T6 | OK | la mission 1 est validée |
| T6 | OK | à la sortie, la sauvegarde existe et le dossier de travail du jeu est retiré |
| T6 | OK | la commande gameshell reprend la sauvegarde, sur la mission 2 |
| T6 | OK | la mission 2 s'affiche après reprise |
| T6 | OK | tapée dans GameShell, la commande mission demande de quitter le jeu d'abord |
| T6 | OK | contrôle du tuteur, sous son compte, fenêtre de 24 lignes : Entrée, barre d'espace, Entrée, gsh exit ; le dossier du stagiaire n'est pas touché |
| T6 | OK | dans une fenêtre de 24 lignes, l'énoncé s'affiche page par page et la touche q rend la main |
| T6 | OK | après une coupure brutale, le jeu repart sur la mission 2 et ne laisse aucun dossier de travail |
| T6 | OK | les 44 missions de GameShell v0.6.0 sont résolues par leur solution automatique sur la cible |
| T9 | OK | verrou dpkg tenu 75 s au lancement par une installation en cours : attente annoncée, rien n'est interrompu, puis bilan vert (121 s) |
| T9 | OK | verrou dpkg tenu par un processus qui n'installe rien et ignore l'arrêt demandé : le bootstrap l'arrête et finit par un bilan vert (47 s) |
| T9 | OK | horloge reculée de six mois : refus propre (code 1, message « Horloge système fausse ») |
| T9 | OK | horloge fausse : « sudo systemctl restart chrony » remet la cible à l'heure (essai 4 sur 30, écart 0 s) |
| T9 | OK | horloge corrigée : le bootstrap relancé donne un bilan vert (45 s) |
| TP | OK | la sonde du dépôt public en https réussit (contrôle préalable) |
| TP | OK | clone par https de l'étiquette publiée v2 : bilan vert, commit installé f01d67d (46 s) |
| T11 | OK | option --proxy, arbre de travail, cible propre : code de retour 0, bilan vert en 50 s, commit installé celui du cycle |
| T11 | OK | option --proxy, arbre de travail, cible propre : apt est passé par le proxy (46 requêtes réussies vers archive.ubuntu.com, 42 paquets téléchargés) |
| T11 | OK | option --proxy, arbre de travail, cible propre : aucun réglage de proxy laissé sur la machine (ni fichier, ni processus, ni systemd, ni session du stagiaire) |
| T11 | OK | option --proxy, arbre de travail, cible propre : mission 8, la session du stagiaire lit la page de http://localhost:8080 |
| T11 | OK | proxy dans l'environnement de root (HTTPS_PROXY seul), sans --proxy : repris pour wget, apt et git, bilan vert en 21 s, 4 requêtes réussies vers archive.ubuntu.com par le proxy |
| T11 | OK | sans proxy : refus propre (code 1), miroir et dépôt injoignables, le remède nomme --proxy, aucune cause inventée |
| T11 | OK | sans proxy : refus en 20 s, pour 90 s au plus |
| T11 | OK | proxy injoignable (mauvais port) : refus propre (code 1) en 1 s, 2 sonde(s) en échec, chacune suivie de « Cause probable : le proxy lui-même ne répond pas : vérifie son adresse et son port. » |
| T11 | OK | proxy qui refuse l'identifiant (407) : refus propre (code 1) en 1 s, 2 sonde(s) en échec, chacune suivie de « Cause probable : le proxy demande un identifiant, ou refuse celui qui est donné. » |
| T11 | OK | proxy qui refuse l'identifiant : 2 réponses 407 au journal du proxy, et le mot de passe donné n'est ni à l'écran ni dans le journal du bootstrap (adresse affichée sans identifiant) |
| T11 | OK | proxy qui interdit l'adresse du dépôt (403) : refus propre (code 1) en 1 s, 1 sonde(s) en échec, chacune suivie de « Cause probable : le proxy interdit cette adresse. » |
| T11 | OK | proxy qui interdit l'adresse du dépôt : le miroir, lui, est joint par le proxy |
| T11 | OK | proxy qui déchiffre le HTTPS : refus propre (code 1) en 1 s, 1 sonde(s) en échec, chacune suivie de « Cause probable : le proxy déchiffre le HTTPS et son certificat n'est pas connu de cette machine (docs/depannage.md, section 3). » |
| T11 | OK | proxy qui déchiffre le HTTPS : le miroir est joint, et le journal du proxy montre le certificat refusé par la cible |
| T11 | OK | proxy écrit en https:// : refus propre (code 2, message « Proxy refusé : attendu http://hote:port (http://, même pour du HTTPS). ») |
| T11 | OK | sans proxy, noms résolus et connexions sans réponse : refus propre (code 1) en 52 s, pour 90 s au plus, et le remède nomme --proxy |
| T11 | OK | après ces refus, la cible est intacte (ni dépôt, ni compte, ni git, ni ansible) |
| T11 | OK | proxy avec identifiant, exporté dans un shell root, cible propre : bilan vert en 47 s, 46 requêtes vers archive.ubuntu.com, 42 paquets et 2 tunnels vers github.com acceptés par le proxy, qui annonce Negotiate, NTLM et Basic (0 refus 407 pour git) |
| T11 | OK | proxy avec identifiant, exporté dans un shell root, cible propre : le mot de passe n'est dans rien de ce que le stagiaire peut lire, ni fichier ni journal du système (où il retrouve pourtant le témoin passé exprès par une commande sudo) |
| T11 | OK | proxy avec identifiant, exporté dans un shell root, cible propre : le mot de passe n'est ni à l'écran, ni dans le journal du bootstrap, ni dans un fichier ou un processus de la machine |
| T11 | OK | proxy avec identifiant, exporté dans un shell root, cible propre : aucun réglage de proxy laissé sur la machine (ni fichier, ni processus, ni systemd, ni session du stagiaire) |
| T11 | OK | proxy avec identifiant, exporté dans un shell root, cible propre : mission 8, la session du stagiaire lit la page de http://localhost:8080 |
| T11 | OK | dépôt public en https par l'option --proxy, second passage : sonde du dépôt réussie, étiquette v2 clonée, bilan vert en 22 s, commit installé f01d67d |
| T11 | OK | dépôt public en https par l'option --proxy, second passage : 2 tunnels CONNECT vers github.com:443 au journal du proxy (sonde, puis git) |
| T11 | OK | mise à jour automatique qui attend le réseau, verrou dpkg en main depuis 45 s : le bootstrap l'arrête (rien n'était en cours d'installation) et finit par un bilan vert en 72 s, par le proxy |
| T11 | OK | coupure d'Internet prouvée avant chacun des 11 cas (sonde directe du miroir en échec, la même réussie par le proxy) |
| T11 | OK | les proxys de lab ont tenu tout le test : 173 requêtes à leurs journaux, aucune erreur interne, arrêt propre |

## Reste à valider à la main

Ce que la boucle de test ne peut pas vérifier, et qui reste à valider par l'encadrant :

- **Lisibilité pour un élève de 3e** : les énoncés et les indices (`ctf/niveaux/*/mission.txt` et `indices.txt`), le message d'accueil, le fichier LISEZ-MOI, le mémo. Ils ont été relus par des relecteurs automatiques, pas par un élève.
- **Impression du mémo** : `docs/memo-commandes.html` doit tenir sur une page A4. Le lab n'a pas d'imprimante.
- **Répétition sous VirtualBox** : les tests tournent sur Proxmox. VirtualBox, VMware et Hyper-V ne sont pas essayés : tout ce que `docs/jour-J.md` dit de VirtualBox vient de son manuel et de son code. Dérouler `docs/jour-J.md` une fois sur un PC Windows avec VirtualBox 7, et noter :
  - la version de VirtualBox, le libellé et l'état de la case d'installation sans surveillance ;
  - le type proposé et les valeurs proposées (mémoire, processeurs, disque) ;
  - la taille de l'écran de la VM, le mode mise à l'échelle, les lignes « vmwgfx » au démarrage ;
  - les durées ;
  - le tube en AltGr + 6, la variante en deux commandes sans tube, Ctrl+Alt+T ;
  - le retrait de l'ISO au redémarrage ;
  - les libellés du câble virtuel, pour le débrancher puis le rebrancher ;
  - l'heure de la VM après une pause, puis après un arrêt complet et un démarrage ;
  - le retour à l'instantané.

  À la fin, exporter la VM en `.ova` : c'est le plan B (`docs/jour-J.md`, section 9), lui-même non essayé. Le proxy n'est pas couvert par cette répétition.
- **Le poste du jour J** : VirtualBox déjà installé (et sa version) ou droits d'administrateur pour l'installer, processeur x64, virtualisation activée, et une VM qui démarre (`docs/jour-J.md`, section 1).
- **L'ISO sur le poste du jour J** : téléchargement et contrôle de l'empreinte SHA256.
- **Un vrai clavier AZERTY dans la VM** : les touches du mémo sont lues dans la définition de la disposition, et le tube a été tapé à l'écran par le moniteur de la VM, pas sur un clavier physique.
- **Le vrai proxy de l'entreprise** : la section 3 de `docs/depannage.md` est essayée avec un proxy de lab (test T11 : proxy simple, proxy à mot de passe simple, refus et leurs lignes « Cause probable »), la sortie directe de la cible étant coupée. Ce proxy de lab annonce trois méthodes (Negotiate, NTLM, Basic) mais n'accepte que le mot de passe simple (Basic), et la cible le joint par une adresse, pas par un nom. Ne sont pas essayés :
  - un vrai proxy d'entreprise ;
  - l'authentification par la session Windows (NTLM, Kerberos) ;
  - l'installation du certificat d'un proxy qui déchiffre le HTTPS, et le moyen de faire entrer ce certificat dans la VM ;
  - l'installeur du système sur un réseau à proxy (câble virtuel débranché) ;
  - la frappe au clavier des commandes du shell root, et l'historique de ce shell.
- **Les réponses à obtenir la veille** (`docs/jour-J.md`, section 1, « Le réseau du poste ») : l'adresse et le port du proxy, en nom et en adresse IP ; s'il demande un identifiant, et de quel type ; s'il déchiffre le HTTPS ; si les quatre adresses de la liste s'ouvrent dans le navigateur du poste. Sans ces réponses, le chemin en ligne se découvre le matin même.
- **ISO hors ligne et image disque** (lot P1) : pas encore écrites, donc rien à valider pour l'instant.

## Sorties réelles

### T1

```text
Journée découverte Linux : préparation de la machine
Journal complet : /var/log/decouverte-bootstrap.log

[1/8] Contrôles préalables
  OK  Système : ubuntu 26.04 amd64
  OK  Espace disque libre : 12476 Mo
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-29 04:13:11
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
  OK  Dépôt en place dans /opt/decouverte (commit 7ca6826).

[6/8] Configuration de la machine (quelques minutes)
  OK  Configuration appliquée (changed=30).

[7/8] Nettoyage
  OK  Fichiers temporaires supprimés, dépôt et journal réservés à root.

[8/8] Vérification
  OK  52 contrôles passés.

================ BILAN ================
OK  système
OK  paquets
OK  comptes
OK  gameshell
OK  ctf
OK  mémo
Ansible : localhost                  : ok=36   changed=30   unreachable=0    failed=0    skipped=1    rescued=0    ignored=0   
Commit : 7ca6826    Durée : 0 min 46 s

BILAN : OK. La machine est prête. Ferme ta session : le stagiaire choisit son prénom sur l'écran de connexion.
```

### T10

```text
Scripts contrôlés : 46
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
  tests/t11-proxy.sh
  tests/ta-accueil.sh
  tests/tp-publication.sh
  tools/lab-reset.sh
  tools/publier.sh
--- niveaux du CTF
00-entrainement : énoncé de 5 lignes, 3 indices, 1 commande(s) dans l'indice 3
01-cachette : énoncé de 6 lignes, 3 indices, 2 commande(s) dans l'indice 3
02-labyrinthe : énoncé de 6 lignes, 3 indices, 3 commande(s) dans l'indice 3
03-journal : énoncé de 5 lignes, 3 indices, 1 commande(s) dans l'indice 3
04-comptage : énoncé de 6 lignes, 3 indices, 1 commande(s) dans l'indice 3
05-coffre : énoncé de 6 lignes, 3 indices, 1 commande(s) dans l'indice 3
06-balise : énoncé de 5 lignes, 3 indices, 2 commande(s) dans l'indice 3
07-espion : énoncé de 6 lignes, 3 indices, 1 commande(s) dans l'indice 3
08-vitrine : énoncé de 6 lignes, 3 indices, 1 commande(s) dans l'indice 3
--- mémo
--- typographie
rien à signaler
--- référence publiée
bootstrap.sh clone par défaut : dépôt « Yaxton/Linux_Discovery4students », référence « v3 »
      9 raw.githubusercontent.com/Yaxton/Linux_Discovery4students/v3/bootstrap.sh
--- shellcheck 0.11.0
--- inventaire résolu par ansible.cfg
ANSIBLE_NOCOWS(/home/ubuntu/decouverte-linux/ansible.cfg) = True
CONFIG_FILE() = /home/ubuntu/decouverte-linux/ansible.cfg
DEFAULT_LOCAL_TMP(env: ANSIBLE_LOCAL_TEMP) = /home/ubuntu/decouverte-linux/dist/rapports/20261129-041206/.ansible/ansible-local-456397mkfgblv8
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

### T11-adresse-interdite

```text
Journée découverte Linux : préparation de la machine
Journal complet : /var/log/decouverte-bootstrap.log
Proxy : http://127.0.0.1:18128 (option --proxy)

[1/8] Contrôles préalables
  OK  Système : ubuntu 26.04 amd64
  OK  Espace disque libre : 12481 Mo
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-29 04:28:48
  OK  Clavier : fr
  OK  Miroir apt joignable : http://archive.ubuntu.com/ubuntu/
  KO  Dépôt git injoignable : https://192.0.2.1/depot.git
      -> Vérifie le réseau. S'il y a un proxy, ajoute --proxy URL : voir docs/depannage.md, section 3.
      Cause probable : le proxy interdit cette adresse.

BILAN : KO. 1 contrôle(s) préalable(s) en échec, rien n'a été modifié.
Corrige puis relance la même commande.
```

### T11-coupure

```text
avant « option --proxy, arbre de travail, cible propre » : accès direct au miroir, code 4 (un échec est attendu) ; par le proxy, code 0 (0 attendu)
avant « proxy dans l'environnement de root (HTTPS_PROXY seul), sans --proxy » : accès direct au miroir, code 4 (un échec est attendu) ; par le proxy, code 0 (0 attendu)
avant « sans proxy » : accès direct au miroir, code 4 (un échec est attendu) ; par le proxy, code 0 (0 attendu)
avant « proxy injoignable (mauvais port) » : accès direct au miroir, code 4 (un échec est attendu) ; par le proxy, code 0 (0 attendu)
avant « proxy qui refuse l'identifiant (407) » : accès direct au miroir, code 4 (un échec est attendu) ; par le proxy, code 0 (0 attendu)
avant « proxy qui interdit l'adresse du dépôt (403) » : accès direct au miroir, code 4 (un échec est attendu) ; par le proxy, code 0 (0 attendu)
avant « proxy qui déchiffre le HTTPS » : accès direct au miroir, code 4 (un échec est attendu) ; par le proxy, code 0 (0 attendu)
avant « sans proxy, noms résolus » : accès direct au miroir, code 124 (un échec est attendu) ; par le proxy, code 0 (0 attendu)
avant « proxy avec identifiant, exporté dans un shell root, cible propre » : accès direct au miroir, code 4 (un échec est attendu) ; par le proxy, code 0 (0 attendu)
avant « dépôt public en https par l'option --proxy, second passage » : accès direct au miroir, code 4 (un échec est attendu) ; par le proxy, code 0 (0 attendu)
avant « mise à jour automatique qui attend le réseau, verrou dpkg en main » : accès direct au miroir, code 124 (un échec est attendu) ; par le proxy, code 0 (0 attendu)
```

### T11-depot-public

```text
Journée découverte Linux : préparation de la machine
Journal complet : /var/log/decouverte-bootstrap.log
Proxy : http://127.0.0.1:18128 (option --proxy)

[1/8] Contrôles préalables
  OK  Système : ubuntu 26.04 amd64
  OK  Espace disque libre : 12439 Mo
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-29 04:31:08
  OK  Clavier : fr
  OK  Miroir apt joignable : http://archive.ubuntu.com/ubuntu/
  OK  Dépôt git joignable : https://github.com/Yaxton/Linux_Discovery4students.git

[2/8] Mises à jour automatiques en pause
  OK  Aucune mise à jour en cours, dpkg est en état.

[3/8] Index des paquets
  OK  Index des paquets à jour.

[4/8] Outils de base (git, ansible-core)
  OK  git version 2.53.0, ansible-core 2.20.1

[5/8] Récupération du dépôt
  OK  Dépôt en place dans /opt/decouverte (commit f01d67d).

[6/8] Configuration de la machine (quelques minutes)
  OK  Configuration appliquée (changed=0).

[7/8] Nettoyage
  OK  Fichiers temporaires supprimés, dépôt et journal réservés à root.

[8/8] Vérification
  OK  52 contrôles passés.

================ BILAN ================
OK  système
OK  paquets
OK  comptes
OK  gameshell
OK  ctf
OK  mémo
Ansible : localhost                  : ok=35   changed=0    unreachable=0    failed=0    skipped=2    rescued=0    ignored=0   
Commit : f01d67d    Durée : 0 min 21 s

BILAN : OK. La machine est prête. Ferme ta session : le stagiaire choisit son prénom sur l'écran de connexion.

--- journal du proxy de lab pendant ce bootstrap (nombre, méthode, hôte, port, code)
     2  CONNECT github.com 443 200
     3  GET archive.ubuntu.com 80 304
     1  GET security.ubuntu.com 80 304
     1  HEAD archive.ubuntu.com 80 200
```

### T11-environnement

```text
Journée découverte Linux : préparation de la machine
Journal complet : /var/log/decouverte-bootstrap.log
Proxy : http://127.0.0.1:18128/ (variable HTTPS_PROXY)

[1/8] Contrôles préalables
  OK  Système : ubuntu 26.04 amd64
  OK  Espace disque libre : 12434 Mo
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-29 04:27:09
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
  OK  Dépôt en place dans /opt/decouverte (commit 7ca6826).

[6/8] Configuration de la machine (quelques minutes)
  OK  Configuration appliquée (changed=0).

[7/8] Nettoyage
  OK  Fichiers temporaires supprimés, dépôt et journal réservés à root.

[8/8] Vérification
  OK  52 contrôles passés.

================ BILAN ================
OK  système
OK  paquets
OK  comptes
OK  gameshell
OK  ctf
OK  mémo
Ansible : localhost                  : ok=35   changed=0    unreachable=0    failed=0    skipped=2    rescued=0    ignored=0   
Commit : 7ca6826    Durée : 0 min 21 s

BILAN : OK. La machine est prête. Ferme ta session : le stagiaire choisit son prénom sur l'écran de connexion.

--- journal du proxy de lab pendant ce bootstrap (nombre, méthode, hôte, port, code)
     3  GET archive.ubuntu.com 80 304
     1  GET security.ubuntu.com 80 304
     1  HEAD archive.ubuntu.com 80 200
```

### T11-https-dechiffre

```text
Journée découverte Linux : préparation de la machine
Journal complet : /var/log/decouverte-bootstrap.log
Proxy : http://127.0.0.1:18130 (option --proxy)

[1/8] Contrôles préalables
  OK  Système : ubuntu 26.04 amd64
  OK  Espace disque libre : 12481 Mo
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-29 04:28:52
  OK  Clavier : fr
  OK  Miroir apt joignable : http://archive.ubuntu.com/ubuntu/
  KO  Dépôt git injoignable : https://github.com/Yaxton/Linux_Discovery4students.git
      -> Vérifie le réseau. S'il y a un proxy, ajoute --proxy URL : voir docs/depannage.md, section 3.
      Cause probable : le proxy déchiffre le HTTPS et son certificat n'est pas connu de cette machine (docs/depannage.md, section 3).

BILAN : KO. 1 contrôle(s) préalable(s) en échec, rien n'a été modifié.
Corrige puis relance la même commande.
```

### T11-identifiant-refuse

```text
Journée découverte Linux : préparation de la machine
Journal complet : /var/log/decouverte-bootstrap.log
Proxy : http://127.0.0.1:18129 (option --proxy, identifiant non affiché)

[1/8] Contrôles préalables
  OK  Système : ubuntu 26.04 amd64
  OK  Espace disque libre : 12481 Mo
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-29 04:28:44
  OK  Clavier : fr
  KO  Miroir apt injoignable : http://archive.ubuntu.com/ubuntu/
      -> Vérifie le réseau de la VM (carte en NAT, câble branché). S'il y a un proxy, ajoute --proxy URL : voir docs/depannage.md, section 3.
      Cause probable : le proxy demande un identifiant, ou refuse celui qui est donné.
  KO  Dépôt git injoignable : https://github.com/Yaxton/Linux_Discovery4students.git
      -> Vérifie le réseau. S'il y a un proxy, ajoute --proxy URL : voir docs/depannage.md, section 3.
      Cause probable : le proxy demande un identifiant, ou refuse celui qui est donné.

BILAN : KO. 2 contrôle(s) préalable(s) en échec, rien n'a été modifié.
Corrige puis relance la même commande.
```

### T11-option-proxy-apres

```text
--- fichiers, processus et environnement de systemd qui portent l'adresse du proxy (127[.]0[.]0[.]1:18128)
recherche terminée
--- variables de proxy dans une session du stagiaire (14 variables lues)
aucune
--- mission 8 : curl http://localhost:8080 dans une session du stagiaire
lignes « Le code de la mission 8 est » : 1
```

### T11-option-proxy

```text
Journée découverte Linux : préparation de la machine
Journal complet : /var/log/decouverte-bootstrap.log
Proxy : http://127.0.0.1:18128 (option --proxy)

[1/8] Contrôles préalables
  OK  Système : ubuntu 26.04 amd64
  OK  Espace disque libre : 12476 Mo
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-29 04:26:14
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
  OK  Dépôt en place dans /opt/decouverte (commit 7ca6826).

[6/8] Configuration de la machine (quelques minutes)
  OK  Configuration appliquée (changed=30).

[7/8] Nettoyage
  OK  Fichiers temporaires supprimés, dépôt et journal réservés à root.

[8/8] Vérification
  OK  52 contrôles passés.

================ BILAN ================
OK  système
OK  paquets
OK  comptes
OK  gameshell
OK  ctf
OK  mémo
Ansible : localhost                  : ok=36   changed=30   unreachable=0    failed=0    skipped=1    rescued=0    ignored=0   
Commit : 7ca6826    Durée : 0 min 50 s

BILAN : OK. La machine est prête. Ferme ta session : le stagiaire choisit son prénom sur l'écran de connexion.

--- journal du proxy de lab pendant ce bootstrap (nombre, méthode, hôte, port, code)
    42  GET archive.ubuntu.com 80 200
     3  GET archive.ubuntu.com 80 304
     1  GET security.ubuntu.com 80 304
     1  HEAD archive.ubuntu.com 80 200
```

### T11-proxy-en-https

```text
KO  Proxy refusé : attendu http://hote:port (http://, même pour du HTTPS).
```

### T11-proxy-injoignable

```text
Journée découverte Linux : préparation de la machine
Journal complet : /var/log/decouverte-bootstrap.log
Proxy : http://127.0.0.1:18127 (option --proxy)

[1/8] Contrôles préalables
  OK  Système : ubuntu 26.04 amd64
  OK  Espace disque libre : 12481 Mo
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-29 04:28:40
  OK  Clavier : fr
  KO  Miroir apt injoignable : http://archive.ubuntu.com/ubuntu/
      -> Vérifie le réseau de la VM (carte en NAT, câble branché). S'il y a un proxy, ajoute --proxy URL : voir docs/depannage.md, section 3.
      Cause probable : le proxy lui-même ne répond pas : vérifie son adresse et son port.
  KO  Dépôt git injoignable : https://github.com/Yaxton/Linux_Discovery4students.git
      -> Vérifie le réseau. S'il y a un proxy, ajoute --proxy URL : voir docs/depannage.md, section 3.
      Cause probable : le proxy lui-même ne répond pas : vérifie son adresse et son port.

BILAN : KO. 2 contrôle(s) préalable(s) en échec, rien n'a été modifié.
Corrige puis relance la même commande.
```

### T11-sans-proxy-noms-resolus

```text
Journée découverte Linux : préparation de la machine
Journal complet : /var/log/decouverte-bootstrap.log

[1/8] Contrôles préalables
  OK  Système : ubuntu 26.04 amd64
  OK  Espace disque libre : 12481 Mo
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-29 04:29:04
  OK  Clavier : fr
  KO  Miroir apt injoignable : http://archive.ubuntu.com/ubuntu/
      -> Vérifie le réseau de la VM (carte en NAT, câble branché). S'il y a un proxy, ajoute --proxy URL : voir docs/depannage.md, section 3.
  KO  Dépôt git injoignable : https://github.com/Yaxton/Linux_Discovery4students.git
      -> Vérifie le réseau. S'il y a un proxy, ajoute --proxy URL : voir docs/depannage.md, section 3.

BILAN : KO. 2 contrôle(s) préalable(s) en échec, rien n'a été modifié.
Corrige puis relance la même commande.
```

### T11-sans-proxy

```text
Journée découverte Linux : préparation de la machine
Journal complet : /var/log/decouverte-bootstrap.log

[1/8] Contrôles préalables
  OK  Système : ubuntu 26.04 amd64
  OK  Espace disque libre : 12481 Mo
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-29 04:28:16
  OK  Clavier : fr
  KO  Miroir apt injoignable : http://archive.ubuntu.com/ubuntu/
      -> Vérifie le réseau de la VM (carte en NAT, câble branché). S'il y a un proxy, ajoute --proxy URL : voir docs/depannage.md, section 3.
  KO  Dépôt git injoignable : https://github.com/Yaxton/Linux_Discovery4students.git
      -> Vérifie le réseau. S'il y a un proxy, ajoute --proxy URL : voir docs/depannage.md, section 3.

BILAN : KO. 2 contrôle(s) préalable(s) en échec, rien n'a été modifié.
Corrige puis relance la même commande.
```

### T11-shell-root-apres

```text
--- fichiers, processus et environnement de systemd qui portent l'adresse du proxy (127[.]0[.]0[.]1:18129)
recherche terminée
--- variables de proxy dans une session du stagiaire (14 variables lues)
aucune
--- mission 8 : curl http://localhost:8080 dans une session du stagiaire
lignes « Le code de la mission 8 est » : 1
```

### T11-shell-root

```text
Journée découverte Linux : préparation de la machine
Journal complet : /var/log/decouverte-bootstrap.log
Proxy : http://127.0.0.1:18129 (variable https_proxy, identifiant non affiché)

[1/8] Contrôles préalables
  OK  Système : ubuntu 26.04 amd64
  OK  Espace disque libre : 12481 Mo
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-29 04:30:13
  OK  Clavier : fr
  OK  Miroir apt joignable : http://archive.ubuntu.com/ubuntu/
  OK  Dépôt git joignable : https://github.com/Yaxton/Linux_Discovery4students.git

[2/8] Mises à jour automatiques en pause
  OK  Aucune mise à jour en cours, dpkg est en état.

[3/8] Index des paquets
  OK  Index des paquets à jour.

[4/8] Outils de base (git, ansible-core)
  OK  git version 2.53.0, ansible-core 2.20.1

[5/8] Récupération du dépôt
  OK  Dépôt en place dans /opt/decouverte (commit f01d67d).

[6/8] Configuration de la machine (quelques minutes)
  OK  Configuration appliquée (changed=30).

[7/8] Nettoyage
  OK  Fichiers temporaires supprimés, dépôt et journal réservés à root.

[8/8] Vérification
  OK  52 contrôles passés.

================ BILAN ================
OK  système
OK  paquets
OK  comptes
OK  gameshell
OK  ctf
OK  mémo
Ansible : localhost                  : ok=36   changed=30   unreachable=0    failed=0    skipped=1    rescued=0    ignored=0   
Commit : f01d67d    Durée : 0 min 47 s

BILAN : OK. La machine est prête. Ferme ta session : le stagiaire choisit son prénom sur l'écran de connexion.

--- journal du proxy de lab pendant ce bootstrap (nombre, méthode, hôte, port, code)
     2  CONNECT github.com 443 200
    42  GET archive.ubuntu.com 80 200
     3  GET archive.ubuntu.com 80 304
     1  GET security.ubuntu.com 80 304
     1  HEAD archive.ubuntu.com 80 200

--- le mot de passe du proxy, là où le stagiaire peut lire
fichiers lus par le stagiaire : 1 avec le témoin
journal du système lu par le stagiaire : 1 ligne(s) avec le témoin, 0 avec le mot de passe du proxy
--- le mot de passe du proxy dans /var/log/decouverte-bootstrap.log : 0 ligne(s)
```

### T11-verrou-reseau-muet

```text
Journée découverte Linux : préparation de la machine
Journal complet : /var/log/decouverte-bootstrap.log
Proxy : http://127.0.0.1:18128 (option --proxy)

[1/8] Contrôles préalables
  OK  Système : ubuntu 26.04 amd64
  OK  Espace disque libre : 12481 Mo
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-29 04:32:38
  OK  Clavier : fr
  OK  Miroir apt joignable : http://archive.ubuntu.com/ubuntu/
  OK  Dépôt git joignable : git://127.0.0.1:19418/decouverte-linux

[2/8] Mises à jour automatiques en pause
  Une mise à jour automatique est en cours : arrêt propre demandé, patience.
  Verrou dpkg occupé, j'attends qu'il se libère (0 s sur 600 au plus)...
  La mise à jour automatique n'installe rien (elle télécharge, ou attend le réseau) : je l'arrête.
  OK  Aucune mise à jour en cours, dpkg est en état.

[3/8] Index des paquets
  OK  Index des paquets à jour.

[4/8] Outils de base (git, ansible-core)
  OK  git version 2.53.0, ansible-core 2.20.1

[5/8] Récupération du dépôt
  OK  Dépôt en place dans /opt/decouverte (commit 7ca6826).

[6/8] Configuration de la machine (quelques minutes)
  OK  Configuration appliquée (changed=30).

[7/8] Nettoyage
  OK  Fichiers temporaires supprimés, dépôt et journal réservés à root.

[8/8] Vérification
  OK  52 contrôles passés.

================ BILAN ================
OK  système
OK  paquets
OK  comptes
OK  gameshell
OK  ctf
OK  mémo
Ansible : localhost                  : ok=36   changed=30   unreachable=0    failed=0    skipped=1    rescued=0    ignored=0   
Commit : 7ca6826    Durée : 1 min 11 s

BILAN : OK. La machine est prête. Ferme ta session : le stagiaire choisit son prénom sur l'écran de connexion.
```

### T2

```text
Journée découverte Linux : préparation de la machine
Journal complet : /var/log/decouverte-bootstrap.log

[1/8] Contrôles préalables
  OK  Système : ubuntu 26.04 amd64
  OK  Espace disque libre : 12432 Mo
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-29 04:13:58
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
  OK  Dépôt en place dans /opt/decouverte (commit 7ca6826).

[6/8] Configuration de la machine (quelques minutes)
  OK  Configuration appliquée (changed=0).

[7/8] Nettoyage
  OK  Fichiers temporaires supprimés, dépôt et journal réservés à root.

[8/8] Vérification
  OK  52 contrôles passés.

================ BILAN ================
OK  système
OK  paquets
OK  comptes
OK  gameshell
OK  ctf
OK  mémo
Ansible : localhost                  : ok=35   changed=0    unreachable=0    failed=0    skipped=2    rescued=0    ignored=0   
Commit : 7ca6826    Durée : 0 min 21 s

BILAN : OK. La machine est prête. Ferme ta session : le stagiaire choisit son prénom sur l'écran de connexion.
```

### T3-mecanique

```text
OK  le jeu commence à l'entraînement
OK  mission affiche l'entraînement et son code
OK  progression affiche 0 sur 8
OK  valider sans code : message clair
OK  valider avec un mauvais code : message clair
OK  valider avec des caractères interdits : message clair
OK  valider avec des lettres accentuées : message clair
OK  valider avec des chiffres tapés sans Maj : message clair
OK  un mauvais code ne fait pas avancer
OK  premier indice
OK  deuxième indice
OK  troisième indice, avec la commande exacte
OK  un quatrième appel redonne le troisième indice
OK  le compteur d'indices s'arrête à 3
OK  valider ignore la casse, les espaces autour, et accepte des espaces à la place des tirets
OK  le bon code fait passer à la mission 1
OK  le compteur d'indices repart de zéro
OK  valider avec le code d'un niveau déjà validé : message clair
OK  valider refuse un mauvais code tapé avec des espaces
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
    | missions/02-labyrinthe/salle-2/couloir-c/porte-3/tresor.txt
    | Tu as trouvé le trésor du labyrinthe !
    | Le code de la mission 2 est : <code masqué>
OK  mission 2 : code trouvé puis validé
=== mission 3 (03-journal) : commandes de l'indice 3
    $ grep ALERTE /var/log/decouverte/serveur.log
    | 2026-12-01 22:41:27 ALERTE connexion de l'ancien administrateur. Voici son code : <code masqué>
OK  mission 3 : code trouvé puis validé
=== mission 4 (04-comptage) : commandes de l'indice 3
    $ grep ERREUR /var/log/decouverte/serveur.log | wc -l
    | 822
OK  mission 4 : code trouvé puis validé
=== mission 5 (05-coffre) : commandes de l'indice 3
    $ sudo cat /srv/coffre/code-secret.txt
    | Coffre ouvert ! Le code de la mission 5 est : <code masqué>
OK  mission 5 : code trouvé puis validé
=== mission 6 (06-balise) : commandes de l'indice 3
    $ sudo systemctl start balise
    $ cat /run/balise/code.txt
    | Balise allumée. Le code de la mission 6 est : <code masqué>
OK  mission 6 : code trouvé puis validé
=== mission 7 (07-espion) : commandes de l'indice 3
    $ ps aux | grep espion
    | espion      5429  0.0  0.1  10272  4248 ?        Ss   04:13   0:00 bash /usr/local/lib/decouverte/espion --code-secret=<code masqué>
    | espion      5450  0.0  0.1  16244  7552 ?        S    04:13   0:00 sleep 3600
    | stagiai+   11318  0.0  0.1  10272  4012 ?        S    04:15   0:00 bash -c ps aux | grep espion
    | stagiai+   11320  0.0  0.0   9256  2664 ?        S    04:15   0:00 grep espion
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

  Tab           complète ce que tu tapes (touche à deux flèches, à gauche du A)
  Flèche haut   rappelle la commande précédente
  Ctrl+C        arrête une commande qui ne répond plus
  aide          affiche le mémo des commandes
  gameshell     lance le jeu du matin       mission   lance la chasse aux codes

stagiaire@cible:~$ 
[pilote] taper : ps aux | grep espion
ps aux | grep espion
espion      5429  0.0  0.1  10272  4248 ?        Ss   04:13   0:00 bash /usr/local/lib/decouverte/espion --code-secret=<code masqué>
espion      5450  0.0  0.1  16244  7552 ?        S    04:13   0:00 sleep 3600
root       11629  0.0  0.1  15060  6492 ?        Ss   04:15   0:00 sudo su - stagiaire -c PILOTE_COLONNES=80 python3 /tmp/decouverte-tests/pilote-pty.py /home/stagiaire /tmp/decouverte-tests/espion.scenario -- bash
root       11631  0.0  0.1  13696  5708 ?        S    04:15   0:00 su - stagiaire -c PILOTE_COLONNES=80 python3 /tmp/decouverte-tests/pilote-pty.py /home/stagiaire /tmp/decouverte-tests/espion.scenario -- bash
stagiai+   11633  9.0  0.3  22928 12372 ?        Ss   04:15   0:00 python3 /tmp/decouverte-tests/pilote-pty.py /home/stagiaire /tmp/decouverte-tests/espion.scenario -- bash
stagiai+   11709  0.0  0.0   9256  2668 pts/0    S+   04:15   0:00 grep --color=auto espion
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
2 fichier:/home/stagiaire/missions/02-labyrinthe/salle-2/couloir-c/porte-3/tresor.txt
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
2 fichier:/home/stagiaire/missions/02-labyrinthe/salle-2/couloir-c/porte-3/tresor.txt
3 fichier:/var/log/decouverte/serveur.log
7 processus:ligne de commande (bash)
FIN
```

### T5-liens-bootstrap

```text
Journée découverte Linux : préparation de la machine
Journal complet : /var/log/decouverte-bootstrap.log

[1/8] Contrôles préalables
  OK  Système : ubuntu 26.04 amd64
  OK  Espace disque libre : 12434 Mo
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-29 04:17:26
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
  OK  Dépôt en place dans /opt/decouverte (commit 7ca6826).

[6/8] Configuration de la machine (quelques minutes)
  OK  Configuration appliquée (changed=2).

[7/8] Nettoyage
  OK  Fichiers temporaires supprimés, dépôt et journal réservés à root.

[8/8] Vérification
  OK  52 contrôles passés.

================ BILAN ================
OK  système
OK  paquets
OK  comptes
OK  gameshell
OK  ctf
OK  mémo
Ansible : localhost                  : ok=35   changed=2    unreachable=0    failed=0    skipped=2    rescued=0    ignored=0   
Commit : 7ca6826    Durée : 0 min 21 s

BILAN : OK. La machine est prête. Ferme ta session : le stagiaire choisit son prénom sur l'écran de connexion.
```

### T5-liens

```text
domaine piégé : fichier lien lien lien lien lien 
root avant : 6e2121093f7b16b1
decouverte-admin etat : code 0
decouverte-admin etat : aucun code affiché
sudo indice : Cette commande se lance depuis le compte du stagiaire. (code 3)
root après : 6e2121093f7b16b1
domaine refait : fichier fichier fichier dossier fichier fichier 
propriétaires : stagiaire 644 stagiaire 644 stagiaire 755 stagiaire 644 stagiaire 644
--- second sabotage : droits retirés, dossier à la place du journal, tube à la place du niveau
/home/stagiaire/.profile: ligne 15: /home/stagiaire/.bashrc: Permission non accordée
domaine abîmé : tube fichier dossier dossier fichier fichier 
decouverte-admin etat, tube à la place du niveau : code 0
OK  Jeu remis à zéro : nouveaux codes, missions refaites, progression effacée.
    Le stagiaire repart de l'entraînement en tapant : mission
decouverte-admin reset : code 0
domaine après reset : fichier fichier fichier dossier fichier fichier 
/home/stagiaire/.profile: ligne 15: /home/stagiaire/.bashrc: Permission non accordée
--- decouverte-admin verifier
BILAN : 52 OK, 0 KO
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
fichiers : b30772cb2da1d2496d2e6676bfe6a677cd1f18eeb0e200ee883fcda650ab4268
groupes de stagiaire : stagiaire adm
--- après le redémarrage
espion.service actif=active lance_au_demarrage=enabled
vitrine.service actif=active lance_au_demarrage=enabled
apt-daily.timer actif=inactive lance_au_demarrage=disabled
apt-daily-upgrade.timer actif=inactive lance_au_demarrage=disabled
processus espion : 1
port 8080 : 200
fichiers : b30772cb2da1d2496d2e6676bfe6a677cd1f18eeb0e200ee883fcda650ab4268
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
OK  ctf : le moteur du jeu liste les niveaux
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
BILAN : 52 OK, 0 KO
```

### T5-reparation

```text
--- decouverte-admin verifier, missions abîmées
KO  ctf : niveau 1 (cachette) : matériel en place et empreinte cohérente
KO  ctf : niveau 2 (labyrinthe) : matériel en place et empreinte cohérente
KO  ctf : niveau 5 (coffre) : matériel en place et empreinte cohérente
KO  ctf : niveau 7 (espion) : matériel en place et empreinte cohérente
BILAN : 48 OK, 4 KO
--- decouverte-ctf installer
MODIFIE
--- decouverte-admin verifier, après remise en place
BILAN : 52 OK, 0 KO
```

### T5-reset

```text
Bravo, tu as compris le principe ! La chasse aux codes commence.

=== Mission 1 sur 8 : Cachette ===
Le code est dans le dossier missions/01-cachette, dans un fichier invisible.
Sous Linux, un fichier dont le nom commence par un point est caché.
Nouvelle commande :   ls -a   affiche tous les fichiers, même les cachés.
Pour lire un fichier :   cat suivi du nom du fichier.
Pour entrer dans le dossier :   cd missions/01-cachette
Si tu te perds, tape cd tout seul : tu reviens chez toi.
Un coup de pouce ? Tape : indice     Tu as le code ? Tape : valider LE-CODE
--- Indice 1 sur 3 ---
Entre dans le dossier : cd missions/01-cachette
Regarde ce qu'il contient avec ls, puis avec ls -a. Vois-tu la différence ?
Ça bloque encore ? Tape de nouveau : indice
OK  Jeu remis à zéro : nouveaux codes, missions refaites, progression effacée.
    Le stagiaire repart de l'entraînement en tapant : mission
progression avant la remise à zéro : 1 1 2 ; après : 0 0 0
```

### T5-resolution

```text
=== mission 0 (00-entrainement) : commandes de l'indice 3
    $ valider <code masqué>
    | Sous Linux, un fichier dont le nom commence par un point est caché.
    | Nouvelle commande :   ls -a   affiche tous les fichiers, même les cachés.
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
    | missions/02-labyrinthe/salle-3/couloir-c/porte-7/tresor.txt
    | Tu as trouvé le trésor du labyrinthe !
    | Le code de la mission 2 est : <code masqué>
OK  mission 2 : code trouvé puis validé
=== mission 3 (03-journal) : commandes de l'indice 3
    $ grep ALERTE /var/log/decouverte/serveur.log
    | 2026-12-02 04:45:29 ALERTE connexion de l'ancien administrateur. Voici son code : <code masqué>
OK  mission 3 : code trouvé puis validé
=== mission 4 (04-comptage) : commandes de l'indice 3
    $ grep ERREUR /var/log/decouverte/serveur.log | wc -l
    | 481
OK  mission 4 : code trouvé puis validé
=== mission 5 (05-coffre) : commandes de l'indice 3
    $ sudo cat /srv/coffre/code-secret.txt
    | Coffre ouvert ! Le code de la mission 5 est : <code masqué>
OK  mission 5 : code trouvé puis validé
=== mission 6 (06-balise) : commandes de l'indice 3
    $ sudo systemctl start balise
    $ cat /run/balise/code.txt
    | Balise allumée. Le code de la mission 6 est : <code masqué>
OK  mission 6 : code trouvé puis validé
=== mission 7 (07-espion) : commandes de l'indice 3
    $ ps aux | grep espion
    | espion     10641  0.0  0.1  10272  4160 ?        Ss   04:17   0:00 bash /usr/local/lib/decouverte/espion --code-secret=<code masqué>
    | espion     10664  0.0  0.1  16244  7492 ?        S    04:17   0:00 sleep 3600
    | stagiai+   11505  0.0  0.0  10272  3900 ?        S    04:17   0:00 bash -c ps aux | grep espion
    | stagiai+   11507  0.0  0.0   9256  2596 ?        S    04:17   0:00 grep espion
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
[pilote] taper : mission
mission
Tu es encore dans le jeu GameShell : la chasse aux codes n'y marche pas.
Quitte d'abord le jeu en tapant :   gsh exit
Puis tape de nouveau ta commande.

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

### T6-controle-du-tuteur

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

  ___________________________________________________________________
 /  __                                                           __  \
|  /  \   Bienvenue dans GameShell !                            /  \  |
|\ \   |                                                       |   / /|
| \___/|  Utiliser et gérer un ordinateur avec un système      |\___/ |
|      |  d'exploitation de type Unix (comme Linux, BSD        |      |
|      |  ou macOS) demande l'utilisation d'une interface      |      |
|      |  en ligne de commande appelée "shell". Dans ce        |      |
|      |  jeu vous allez apprendre à utiliser le shell au      |      |
|      |  travers de diverses missions impliquant des tâches   |      |
|      |  habituelles comme :                                  |      |
|      |    - créer des répertoires,                           |      |
|      |    - créer, éditer ou visualiser des fichiers,        |      |
|      |    - chercher les fichiers satisfaisant certains      |      |
|      |      critères,                                        |      |
|      |    - lancer ou arrêter des programmes,                |      |
|      |    - etc.                                             |      |
|      |                                                       |      |
|      |  Durant votre aventure il vous sera demandé de        |      |
|      |  vous rendre dans des lieux, d'interagir avec des     |      |
|      |  personnages, et de trouver des objets. Cependant,    |      |
|      |  gardez à l'esprit que tous ces éléments du jeu       |      |
[Appuyer sur la barre d'espace pour continuer, 'q' pour quitter.]
[pilote] touche : espace
|      |  font référence à des concepts standards : des        |      |
|      |  répertoires, des programmes, et des fichiers (avec   |      |
|      |  un contenu qui peut être aléatoire). Ainsi, par      |      |
|      |  exemple :                                            |      |
|      |    - "construire une hutte" signifie créer un         |      |
|      |      dossier "Hutte",                                 |      |
|      |    - "mettre la pièce dans le coffre" signifie        |      |
|      |      déplacer un fichier "piece" dans un répertoire   |      |
|      |      "Coffre".                                        |      |
|      |                                                       |      |
 \     |_______________________________________________________|     /
  \___/                                                         \___/


Appuyez sur Entrée pour continuer.
[pilote] touche : entree


  |                                                   |
--+---------------------------------------------------+--
  | Utilisez la commande                              |
  |   $ gsh goal                                      |
  | pour découvrir votre première mission.            |
  |                                                   |
  | Vous pouvez vérifier si l'objectif est atteint    |
  | avec                                              |
  |   $ gsh check                                     |
  |                                                   |
  | La commande                                       |
  |   $ gsh help                                      |
  | affiche la liste des commandes (gsh) disponibles. |
--+---------------------------------------------------+--
  |                                                   |

[mission 1] $ 
[pilote] taper : gsh exit
gsh exit
exit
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

                                                            .---.
                                                           /  .  \
                                                          |\_/|   |
                                                          |   |  /|
  .-------------------------------------------------------------' |
 /  .-.                                                           |
|  /   \                                                          |
| |\_.  |   Objectif                                              |
|\|  | /|   ========                                              |
| `---' |                                                         |
|       |   Allez dans la cave du château.                        |
|       |                                                         |
|       |                                                         |
|       |   Objectif secondaire                                   |
|       |   -------------------                                   |
|       |                                                         |
|       |   Apprenez à faire la différence entre ``cd -`` et      |
|       |   ``cd ..``.                                            |
|       |                                                         |
|       |                                                         |
|       |   Commandes utiles                                      |
|       |   ================                                      |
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

  ,-------------------------------------------------------------------------------------------------------------------------------------.
 (_\                                                                                                                                     \
    |  Bienvenue dans GameShell !                                                                                                         |
    |                                                                                                                                     |
    |  Utiliser et gérer un ordinateur avec un système d'exploitation de type Unix (comme Linux, BSD ou macOS) demande l'utilisation      |
    |  d'une interface en ligne de commande appelée "shell". Dans ce jeu vous allez apprendre à utiliser le shell au travers de diverses  |
    |  missions impliquant des tâches habituelles comme :                                                                                 |
    |    - créer des répertoires,                                                                                                         |
    |    - créer, éditer ou visualiser des fichiers,                                                                                      |
    |    - chercher les fichiers satisfaisant certains critères,                                                                          |
    |    - lancer ou arrêter des programmes,                                                                                              |
    |    - etc.                                                                                                                           |
    |                                                                                                                                     |
    |  Durant votre aventure il vous sera demandé de vous rendre dans des lieux, d'interagir avec des personnages, et de trouver des      |
    |  objets. Cependant, gardez à l'esprit que tous ces éléments du jeu font référence à des concepts standards : des répertoires, des   |
    |  programmes, et des fichiers (avec un contenu qui peut être aléatoire). Ainsi, par exemple :                                        |
    |    - "construire une hutte" signifie créer un dossier "Hutte",                                                                      |
    |    - "mettre la pièce dans le coffre" signifie déplacer un fichier "piece" dans un répertoire "Coffre".                             |
   _|                                                                                                                                     |
  (_/_______________________________________________________________________________________________________________________________(*)___/
                                                                                                                                     \\
                                                                                                                                      ))
                                                                                                                                      ^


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

  .------------------------------------------------------------------------------------------------------------------------------------------------.
 /  .-.                                                                                                                                        .-.  \
|  /   \                                                                                                                                      /   \  |
| |\_.  |   Objectif                                                                                                                         |    /| |
|\|  | /|   ========                                                                                                                         |\  | |/|
| `---' |                                                                                                                                    | `---' |
|       |   Allez tout en haut du donjon.                                                                                                    |       |
|       |                                                                                                                                    |       |
|       |                                                                                                                                    |       |
|       |   Commandes utiles                                                                                                                 |       |
|       |   ================                                                                                                                 |       |
|       |                                                                                                                                    |       |
|       |   cd LIEU                                                                                                                          |       |
|       |     Se déplace vers le lieu donné.                                                                                                 |       |
|       |     Note : ``cd`` est une abréviation pour "change directory".                                                                     |       |
|       |                                                                                                                                    |       |
|       |   ls                                                                                                                               |       |
|       |     Liste les lieux accessibles depuis la position actuelle.                                                                       |       |
|       |     Note : ``ls`` est une abréviation pour "liste".                                                                                |       |
|       |                                                                                                                                    |       |
|       |   pwd                                                                                                                              |       |
|       |     Affiche la position actuelle.                                                                                                  |       |
|       |     Note : ``pwd`` est une abréviation pour "print working directory".                                                             |       |
|       |                                                                                                                                    |       |
|       |   gsh check                                                                                                                        |       |
|       |     Vérifie si l'objectif de la mission a été atteint.                                                                             |       |
|       |                                                                                                                                    |       |
|       |   gsh reset                                                                                                                        |       |
|       |     Ré-initialise la mission au début.                                                                                             |       |
|       |                                                                                                                                    |       |
|       |                                                                                                                                    |       |
|       |   Remarque                                                                                                                         |       |
|       |   --------                                                                                                                         |       |
|       |                                                                                                                                    |       |
|       |   Les termes apparaissant en MAJUSCULES dans les commandes sont des méta-variables : vous devez les remplacer par des valeurs      |       |
|       |   (chaines de caractères) appropriées.                                                                                             |       |
|       |                                                                                                                                    |       |
|       |   La plupart des systèmes de fichiers différencient les caractères majuscules et minuscules. Faites attention à utiliser le bon    |       |
|       |   chemin.                                                                                                                          |       |
|       |                                                                                                                                    |       |
|       |------------------------------------------------------------------------------------------------------------------------------------|       |
\       |                                                                                                                                    |       /
 \     /                                                                                                                                      \     /
  `---'                                                                                                                                        `---'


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

     _____________________________________________________________________________________________________________________________
    /\                                                                                                                            \
(O)===)><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><)==(O)
    \/''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''/
    (                                                                                                                            (
     )  Objectif                                                                                                                  )
    (   ========                                                                                                                 (
     )                                                                                                                            )
    (   Allez dans la cave du château.                                                                                           (
     )                                                                                                                            )
    (                                                                                                                            (
     )  Objectif secondaire                                                                                                       )
    (   -------------------                                                                                                      (
     )                                                                                                                            )
    (   Apprenez à faire la différence entre ``cd -`` et ``cd ..``.                                                              (
     )                                                                                                                            )
    (                                                                                                                            (
     )  Commandes utiles                                                                                                          )
    (   ================                                                                                                         (
     )                                                                                                                            )
    (   cd -                                                                                                                     (
     )    Retourne dans le lieu précédent.                                                                                        )
    (                                                                                                                            (
     )  cd ..                                                                                                                     )
    (     Se déplace dans le répertoire parent (le lieu qui se trouve "avant" le lieu actuel dans la liste donnée par ``pwd``).  (
     )                                                                                                                            )
    (   pwd                                                                                                                      (
     )    Affiche la position actuelle.                                                                                           )
    (                                                                                                                            (
    /\''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''\
(O)===)><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><)==(O)
    \/____________________________________________________________________________________________________________________________/


[utilisez 'gsh help' pour obtenir une liste de commandes possibles]
[mission 2] $ 
[pilote] taper : mission
mission
Tu es encore dans le jeu GameShell : la chasse aux codes n'y marche pas.
Quitte d'abord le jeu en tapant :   gsh exit
Puis tape de nouveau ta commande.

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
  OK  Horloge système : 2026-11-29 04:12:28
  OK  Clavier : fr
  OK  Miroir apt joignable : http://archive.ubuntu.com/ubuntu/
  OK  Dépôt git joignable : git://127.0.0.1:19418/decouverte-linux

BILAN : KO. 1 contrôle(s) préalable(s) en échec, rien n'a été modifié.
Corrige puis relance la même commande.
```

### T9-horloge-apres

```text
Journée découverte Linux : préparation de la machine
Journal complet : /var/log/decouverte-bootstrap.log

[1/8] Contrôles préalables
  OK  Système : ubuntu 26.04 amd64
  OK  Espace disque libre : 12460 Mo
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-29 04:24:13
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
  OK  Dépôt en place dans /opt/decouverte (commit 7ca6826).

[6/8] Configuration de la machine (quelques minutes)
  OK  Configuration appliquée (changed=30).

[7/8] Nettoyage
  OK  Fichiers temporaires supprimés, dépôt et journal réservés à root.

[8/8] Vérification
  OK  52 contrôles passés.

================ BILAN ================
OK  système
OK  paquets
OK  comptes
OK  gameshell
OK  ctf
OK  mémo
Ansible : localhost                  : ok=36   changed=30   unreachable=0    failed=0    skipped=1    rescued=0    ignored=0   
Commit : 7ca6826    Durée : 0 min 45 s

BILAN : OK. La machine est prête. Ferme ta session : le stagiaire choisit son prénom sur l'écran de connexion.
```

### T9-horloge

```text
Journée découverte Linux : préparation de la machine
Journal complet : /var/log/decouverte-bootstrap.log

[1/8] Contrôles préalables
  OK  Système : ubuntu 26.04 amd64
  OK  Espace disque libre : 12471 Mo
  OK  Mémoire : 3910 Mo
  KO  Horloge système fausse : 2026-06-01 09:00:00
      -> Règle l'heure : sudo systemctl restart chrony   (sans réseau ou derrière un proxy : sudo date -s 'AAAA-MM-JJ HH:MM')
  OK  Clavier : fr
  OK  Miroir apt joignable : http://archive.ubuntu.com/ubuntu/
  KO  Horloge décalée de -4340 h par rapport au miroir apt
      -> Règle l'heure : sudo systemctl restart chrony   (sans réseau ou derrière un proxy : sudo date -s 'AAAA-MM-JJ HH:MM')
  OK  Dépôt git joignable : git://127.0.0.1:19418/decouverte-linux

BILAN : KO. 2 contrôle(s) préalable(s) en échec, rien n'a été modifié.
Corrige puis relance la même commande.
```

### T9-mauvais-os

```text
Journée découverte Linux : préparation de la machine
Journal complet : /var/log/decouverte-bootstrap.log

[1/8] Contrôles préalables
  KO  Système non prévu : debian 12 amd64 (attendu : ubuntu 26.04 amd64)
      -> Réinstalle la VM depuis l'ISO de référence indiquée dans le README.
  OK  Espace disque libre : 12476 Mo
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-29 04:12:28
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
  OK  Espace disque libre : 12476 Mo
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-29 04:12:59
  OK  Clavier : fr
  KO  Miroir apt injoignable : http://archive.ubuntu.com/ubuntu/
      -> Vérifie le réseau de la VM (carte en NAT, câble branché). S'il y a un proxy, ajoute --proxy URL : voir docs/depannage.md, section 3.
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
--- coupure à l'octet 6000 sur 31139
bash: line 167: syntax error: unexpected end of file from `for' command on line 165
--- coupure à l'octet 31109 sur 31139
bash: line 801: syntax error: unexpected end of file from `{' command on line 800
--- coupure à l'octet 31119 sur 31139
bash: line 801: syntax error: unexpected end of file from `{' command on line 800
--- coupure à l'octet 31127 sur 31139
bash: line 801: syntax error: unexpected end of file from `{' command on line 800
--- coupure à l'octet 31133 sur 31139
bash: line 800: unexpected EOF while looking for matching `"'
--- coupure à l'octet 31137 sur 31139
bash: line 801: syntax error: unexpected end of file from `{' command on line 800
```

### T9-verrou-sans-installation

```text
Journée découverte Linux : préparation de la machine
Journal complet : /var/log/decouverte-bootstrap.log

[1/8] Contrôles préalables
  OK  Système : ubuntu 26.04 amd64
  OK  Espace disque libre : 12437 Mo
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-29 04:23:04
  OK  Clavier : fr
  OK  Miroir apt joignable : http://archive.ubuntu.com/ubuntu/
  OK  Dépôt git joignable : git://127.0.0.1:19418/decouverte-linux

[2/8] Mises à jour automatiques en pause
  Une mise à jour automatique est en cours : arrêt propre demandé, patience.
  Verrou dpkg occupé, j'attends qu'il se libère (0 s sur 600 au plus)...
  La mise à jour automatique n'installe rien (elle télécharge, ou attend le réseau) : je l'arrête.
  OK  Aucune mise à jour en cours, dpkg est en état.

[3/8] Index des paquets
  OK  Index des paquets à jour.

[4/8] Outils de base (git, ansible-core)
  OK  git version 2.53.0, ansible-core 2.20.1

[5/8] Récupération du dépôt
  OK  Dépôt en place dans /opt/decouverte (commit 7ca6826).

[6/8] Configuration de la machine (quelques minutes)
  OK  Configuration appliquée (changed=0).

[7/8] Nettoyage
  OK  Fichiers temporaires supprimés, dépôt et journal réservés à root.

[8/8] Vérification
  OK  52 contrôles passés.

================ BILAN ================
OK  système
OK  paquets
OK  comptes
OK  gameshell
OK  ctf
OK  mémo
Ansible : localhost                  : ok=35   changed=0    unreachable=0    failed=0    skipped=2    rescued=0    ignored=0   
Commit : 7ca6826    Durée : 0 min 47 s

BILAN : OK. La machine est prête. Ferme ta session : le stagiaire choisit son prénom sur l'écran de connexion.
```

### T9-verrou

```text
Journée découverte Linux : préparation de la machine
Journal complet : /var/log/decouverte-bootstrap.log

[1/8] Contrôles préalables
  OK  Système : ubuntu 26.04 amd64
  OK  Espace disque libre : 12481 Mo
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-29 04:21:01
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
  OK  Dépôt en place dans /opt/decouverte (commit 7ca6826).

[6/8] Configuration de la machine (quelques minutes)
  OK  Configuration appliquée (changed=30).

[7/8] Nettoyage
  OK  Fichiers temporaires supprimés, dépôt et journal réservés à root.

[8/8] Vérification
  OK  52 contrôles passés.

================ BILAN ================
OK  système
OK  paquets
OK  comptes
OK  gameshell
OK  ctf
OK  mémo
Ansible : localhost                  : ok=36   changed=30   unreachable=0    failed=0    skipped=1    rescued=0    ignored=0   
Commit : 7ca6826    Durée : 2 min 1 s

BILAN : OK. La machine est prête. Ferme ta session : le stagiaire choisit son prénom sur l'écran de connexion.
```

### TA-clavier-bootstrap

```text
Journée découverte Linux : préparation de la machine
Journal complet : /var/log/decouverte-bootstrap.log

[1/8] Contrôles préalables
  OK  Système : ubuntu 26.04 amd64
  OK  Espace disque libre : 12433 Mo
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-29 04:19:05
  !!  Clavier : disposition 'us' au lieu de 'fr' (AZERTY)
      -> Le bootstrap continue. À la fin, corrige avec : sudo decouverte-admin clavier   (te fera aussi choisir de nouveau ton mot de passe)
  OK  Miroir apt joignable : http://archive.ubuntu.com/ubuntu/
  OK  Dépôt git joignable : git://127.0.0.1:19418/decouverte-linux

[2/8] Mises à jour automatiques en pause
  OK  Aucune mise à jour en cours, dpkg est en état.

[3/8] Index des paquets
  OK  Index des paquets à jour.

[4/8] Outils de base (git, ansible-core)
  OK  git version 2.53.0, ansible-core 2.20.1

[5/8] Récupération du dépôt
  OK  Dépôt en place dans /opt/decouverte (commit 7ca6826).

[6/8] Configuration de la machine (quelques minutes)
  OK  Configuration appliquée (changed=0).

[7/8] Nettoyage
  OK  Fichiers temporaires supprimés, dépôt et journal réservés à root.

[8/8] Vérification
  OK  52 contrôles passés.

================ BILAN ================
OK  système
OK  paquets
OK  comptes
OK  gameshell
OK  ctf
OK  mémo
!!  Clavier : disposition 'us' au lieu de 'fr' (AZERTY)
    -> Le bootstrap continue. À la fin, corrige avec : sudo decouverte-admin clavier   (te fera aussi choisir de nouveau ton mot de passe)
Ansible : localhost                  : ok=35   changed=0    unreachable=0    failed=0    skipped=2    rescued=0    ignored=0   
Commit : 7ca6826    Durée : 0 min 20 s

BILAN : OK. La machine est prête. Ferme ta session : le stagiaire choisit son prénom sur l'écran de connexion.
```

### TA-clavier-sans-terminal

```text
OK  Clavier réglé en français (AZERTY), pour toutes les sessions.
    Si une session déjà ouverte reste en QWERTY, tape dedans : setxkbmap fr

!!  Ton mot de passe a été choisi avec l'ancien clavier : les mêmes touches
    ne donnent plus les mêmes caractères. Choisis-le de nouveau maintenant
    (si tu viens de le faire, redonne le même).
    Tape tout de suite : sudo passwd tuteur
OK  Clavier réglé en français (AZERTY), pour toutes les sessions.
    Si une session déjà ouverte reste en QWERTY, tape dedans : setxkbmap fr
```

### TA-clavier

```text
écran avant correction : us
tuteur@cible:~$ 
[pilote] taper : sudo decouverte-admin clavier
sudo decouverte-admin clavier
OK  Clavier réglé en français (AZERTY), pour toutes les sessions.
    Si une session déjà ouverte reste en QWERTY, tape dedans : setxkbmap fr

!!  Ton mot de passe a été choisi avec l'ancien clavier : les mêmes touches
    ne donnent plus les mêmes caractères. Choisis-le de nouveau maintenant
    (si tu viens de le faire, redonne le même).
Nouveau mot de passe : 
[pilote] taper : bonjourlinux

Retapez le nouveau mot de passe : 
[pilote] taper : bonjourlinux

passwd : mot de passe mis à jour avec succès
tuteur@cible:~$ 
[pilote] taper : exit
exit
exit

fichier après correction : XKBLAYOUT="fr" XKBVARIANT=""
écran après correction : fr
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
  OK  Espace disque libre : 12433 Mo
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-29 04:17:57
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
  OK  Dépôt en place dans /opt/decouverte (commit 7ca6826).

[6/8] Configuration de la machine (quelques minutes)
  OK  Configuration appliquée (changed=1).

[7/8] Nettoyage
  OK  Fichiers temporaires supprimés, dépôt et journal réservés à root.

[8/8] Vérification
  OK  52 contrôles passés.

================ BILAN ================
OK  système
OK  paquets
OK  comptes
OK  gameshell
OK  ctf
OK  mémo
!!  paquets optionnels non installés : decouverte-paquet-inexistant 
Ansible : localhost                  : ok=35   changed=1    unreachable=0    failed=0    skipped=2    rescued=1    ignored=0   
Commit : 7ca6826    Durée : 0 min 25 s

BILAN : OK. La machine est prête. Ferme ta session : le stagiaire choisit son prénom sur l'écran de connexion.
```

### TA-prenom-compose

```text
Journée découverte Linux : préparation de la machine
Journal complet : /var/log/decouverte-bootstrap.log

[1/8] Contrôles préalables
  OK  Système : ubuntu 26.04 amd64
  OK  Espace disque libre : 12433 Mo
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-29 04:18:23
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
  OK  Dépôt en place dans /opt/decouverte (commit 7ca6826).

[6/8] Configuration de la machine (quelques minutes)
  OK  Configuration appliquée (changed=5).

[7/8] Nettoyage
  OK  Fichiers temporaires supprimés, dépôt et journal réservés à root.

[8/8] Vérification
  OK  52 contrôles passés.

================ BILAN ================
OK  système
OK  paquets
OK  comptes
OK  gameshell
OK  ctf
OK  mémo
Ansible : localhost                  : ok=35   changed=5    unreachable=0    failed=0    skipped=2    rescued=0    ignored=0   
Commit : 7ca6826    Durée : 0 min 21 s

BILAN : OK. La machine est prête. Ferme ta session : le stagiaire choisit son prénom sur l'écran de connexion.
```

### TA-prenom-retour

```text
Journée découverte Linux : préparation de la machine
Journal complet : /var/log/decouverte-bootstrap.log

[1/8] Contrôles préalables
  OK  Système : ubuntu 26.04 amd64
  OK  Espace disque libre : 12433 Mo
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-29 04:18:44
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
  OK  Dépôt en place dans /opt/decouverte (commit 7ca6826).

[6/8] Configuration de la machine (quelques minutes)
  OK  Configuration appliquée (changed=4).

[7/8] Nettoyage
  OK  Fichiers temporaires supprimés, dépôt et journal réservés à root.

[8/8] Vérification
  OK  52 contrôles passés.

================ BILAN ================
OK  système
OK  paquets
OK  comptes
OK  gameshell
OK  ctf
OK  mémo
Ansible : localhost                  : ok=35   changed=4    unreachable=0    failed=0    skipped=2    rescued=0    ignored=0   
Commit : 7ca6826    Durée : 0 min 20 s

BILAN : OK. La machine est prête. Ferme ta session : le stagiaire choisit son prénom sur l'écran de connexion.
```

### TA-terminal-prenom-compose

```text

  Bonjour Zoé-Lou d'Arc ! Bienvenue dans le terminal de ta machine Linux.

  Tab           complète ce que tu tapes (touche à deux flèches, à gauche du A)
  Flèche haut   rappelle la commande précédente
  Ctrl+C        arrête une commande qui ne répond plus
  aide          affiche le mémo des commandes
  gameshell     lance le jeu du matin       mission   lance la chasse aux codes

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
  Tab                     complète ce que tu tapes (touche à gauche du A)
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

### TA-terminal

```text

  Bonjour Alex ! Bienvenue dans le terminal de ta machine Linux.

  Tab           complète ce que tu tapes (touche à deux flèches, à gauche du A)
  Flèche haut   rappelle la commande précédente
  Ctrl+C        arrête une commande qui ne répond plus
  aide          affiche le mémo des commandes
  gameshell     lance le jeu du matin       mission   lance la chasse aux codes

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
  Tab                     complète ce que tu tapes (touche à gauche du A)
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

### TP-depot-public

```text
Journée découverte Linux : préparation de la machine
Journal complet : /var/log/decouverte-bootstrap.log

[1/8] Contrôles préalables
  OK  Système : ubuntu 26.04 amd64
  OK  Espace disque libre : 12481 Mo
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-29 04:25:10
  OK  Clavier : fr
  OK  Miroir apt joignable : http://archive.ubuntu.com/ubuntu/
  OK  Dépôt git joignable : https://github.com/Yaxton/Linux_Discovery4students.git

[2/8] Mises à jour automatiques en pause
  OK  Aucune mise à jour en cours, dpkg est en état.

[3/8] Index des paquets
  OK  Index des paquets à jour.

[4/8] Outils de base (git, ansible-core)
  OK  git version 2.53.0, ansible-core 2.20.1

[5/8] Récupération du dépôt
  OK  Dépôt en place dans /opt/decouverte (commit f01d67d).

[6/8] Configuration de la machine (quelques minutes)
  OK  Configuration appliquée (changed=30).

[7/8] Nettoyage
  OK  Fichiers temporaires supprimés, dépôt et journal réservés à root.

[8/8] Vérification
  OK  52 contrôles passés.

================ BILAN ================
OK  système
OK  paquets
OK  comptes
OK  gameshell
OK  ctf
OK  mémo
Ansible : localhost                  : ok=36   changed=30   unreachable=0    failed=0    skipped=1    rescued=0    ignored=0   
Commit : f01d67d    Durée : 0 min 47 s

BILAN : OK. La machine est prête. Ferme ta session : le stagiaire choisit son prénom sur l'écran de connexion.
```
