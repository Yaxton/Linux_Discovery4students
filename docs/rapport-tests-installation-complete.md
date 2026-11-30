# Rapport de tests

Rapport écrit par `tests/run-all.sh`. Toutes les sorties ci-dessous sont réelles.

| | |
|---|---|
| Date | 2026-11-30 01:18:00 CET |
| ISO de référence | `xubuntu-26.04.1-desktop-amd64.iso` |
| SHA256 de l'ISO | `0cd5160f72ae6b7a26be7a29248b60cbd579b9e6aa8fbd274e95264da0ade43d` |
| `media-info` de la cible | Xubuntu 26.04.1 LTS "Resolute Raccoon" - Release amd64 (20260826.1) |
| Base de test | installation automatique complète « Xubuntu Desktop » (choix par défaut de l'installeur), sans réseau |
| Commit | `5cab49f` (arbre de travail identique au commit : oui) |
| Tests demandés | T10 T9 T1 T2 T3 T5 T6 TA T7 TP T11 |
| Durée du bootstrap (T1) | 55 s |
| Durée du second passage (T2) | 28 s |
| Durée du cycle | 1555 s |
| Résultat | 119 OK, 0 KO |

## Résultats

| Test | Résultat | Détail |
|---|---|---|
| T10 | OK | bash -n : 56 scripts sans erreur de syntaxe |
| T10 | OK | python3 -m py_compile : scripts Python sans erreur de syntaxe |
| T10 | OK | niveaux du CTF : énoncés de 6 lignes au plus, lignes de 79 colonnes au plus, trois indices, une commande dans le troisième |
| T10 | OK | mémo : les trois formes sont à jour avec leur source, lignes de 79 caractères au plus |
| T10 | OK | fiche du site web et tickets : lignes de 79 colonnes au plus, chaque ticket donne sa solution en commandes |
| T10 | OK | typographie : ni tiret cadratin ni flèche Unicode dans les textes |
| T10 | OK | référence publiée : bootstrap.sh et les commandes de la documentation pointent tous sur « v4 » |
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
| T1 | OK | code de retour 0, bilan vert, durée 0 min 55 s |
| T1 | OK | le commit installé sur la cible est celui servi par le cycle |
| T1 | OK | objectif de durée tenu : 55 s pour 300 s au plus |
| T2 | OK | code de retour 0, bilan vert, durée 28 s |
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
| T5 | OK | liens posés par le stagiaire vers des fichiers de root (progression, missions, mémo, LISEZ-MOI, .bashrc, raccourci, fiche et page du site web) : le bootstrap ne suit rien, aucun code affiché, « sudo indice » refusé, son domaine est refait |
| T5 | OK | droits retirés sur missions, dossier à la place du journal, tube à la place du niveau : etat répond, reset remet tout en place, verifier sans KO |
| T5 | OK | decouverte-admin reset : nouveaux codes, et une partie entamée (mission 1, un indice vu) revient à zéro, journal vidé |
| T5 | OK | après remise à zéro, les 8 missions sont de nouveau résolues par les indices |
| TA | OK | à l'ouverture d'un terminal : bannière au prénom, puis 5 lignes (Tab, flèche haut, Ctrl+C, aide, gameshell, mission) |
| TA | OK | aide affiche le mémo, les touches AZERTY et les gadgets avec un exemple |
| TA | OK | mémo et LISEZ-MOI chez le stagiaire, les 9 commandes de la liste des gadgets sont installées |
| TA | OK | paquet optionnel introuvable : bilan vert, code 0, et le paquet manquant est nommé dans le bilan |
| TA | OK | la machine a déjà un navigateur (Firefox) : le bootstrap n'en demande pas d'autre, rien à signaler dans le bilan |
| TA | OK | prénom « Zoé-Lou d'Arc » : bilan vert, et l'accueil du terminal l'affiche tel quel |
| TA | OK | prénom « Zoé-Lou d'Arc » : la page de départ du site web, que le stagiaire n'avait pas modifiée, suit le changement de prénom et le porte tel quel |
| TA | OK | retour au prénom « Alex » alors que le stagiaire a modifié la page de son site : bilan vert, sa page n'est pas touchée (même empreinte avant et après) |
| TA | OK | configuration de nginx abîmée (une ligne en trop, site désactivé) : la relance du bootstrap la remet en place |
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
| T7 | OK | après le bootstrap : nginx est installé, arrêté et désactivé, rien n'écoute sur le port 80 |
| T7 | OK | racine /srv/site au stagiaire, raccourci « site », page de départ au prénom « Alex », fiche LISEZ-MOI.txt, journal d'accès lisible par le stagiaire |
| T7 | OK | la fiche et les deux tickets tiennent en 79 colonnes ; les commandes que le test tape dans les terminaux sont écrites dans la fiche |
| T7 | OK | avant la promotion : « sudo systemctl start nginx » est refusé au stagiaire, nginx reste arrêté |
| T7 | OK | promotion : le stagiaire entre dans le groupe sudo, et le message dit où est la suite (la fiche du site, et la commande pour la lire) |
| T7 | OK | en tant que stagiaire, session ouverte avant la promotion, commandes des étapes 1 et 2 de la fiche (sudo avec son mot de passe) : nginx passe de inactive (dead) à active (running), puis est activé au démarrage |
| T7 | OK | nginx n'écoute que sur 127.0.0.1:80 : http://localhost répond, et par l'adresse du réseau de la machine, rien ne répond |
| T7 | OK | « curl http://localhost » tapé par le stagiaire : la page est servie, avec son prénom |
| T7 | OK | page modifiée par le stagiaire avec nano dans un vrai terminal (cd, cd site, nano index.html, Ctrl+O, Entrée, Ctrl+X), puis resservie avec sa modification |
| T7 | OK | « tail -f /var/log/nginx/access.log » dans un terminal du stagiaire : sa visite y apparaît en direct (code 200), Ctrl+C rend la main |
| T7 | OK | second bootstrap, serveur démarré et page modifiée : bilan vert, changed=0, la page du stagiaire est gardée, nginx toujours démarré et activé (même processus) |
| T7 | OK | après un redémarrage de la machine, nginx est reparti tout seul (étape 2 de la fiche) et sert la page modifiée par le stagiaire |
| T7 | OK | incident 1 (serveur arrêté) : lancé par l'encadrant, symptôme constaté par le stagiaire (code 000), ticket déposé chez lui, solution du ticket tapée par lui, le site répond de nouveau (200) ; verifier sans KO pendant la panne |
| T7 | OK | incident 2 (page interdite) : lancé par l'encadrant, symptôme constaté par le stagiaire (code 403), ticket déposé chez lui, solution du ticket tapée par lui, le site répond de nouveau (200) ; verifier sans KO pendant la panne |
| T7 | OK | un incident demandé sur un site déjà en panne est refusé sans rien casser de plus ; un numéro inconnu ou absent est refusé |
| T7 | OK | decouverte-admin etat montre l'état du site : serveur démarré, lancé au démarrage, réponse 200 |
| T7 | OK | reparer depuis des états abîmés (serveur arrêté et désactivé, page en 000, page effacée, raccourci remplacé par un fichier, tickets remplacé par un lien vers un dossier de root, page créée avec sudo, nginx lancé à la main hors de son service, tout à la fois) : 19 contrôles passés, le site revient chaque fois à l'état nominal |
| T7 | OK | pendant ces réparations, rien de ce qui est à root n'a changé (même empreinte avant et après), liens vers /etc/sudoers.d, /etc/shadow et le coffre compris |
| T7 | OK | dans une session Xfce du stagiaire (écran virtuel), l'entrée « Navigateur Web » du menu ouvre le navigateur de la machine, sur l'adresse http://localhost qu'on lui donne, deux fois : deux visites, deux réponses 200 dans le journal d'accès ; écran relevé dans T7-menu.png et T7-navigateur.png |
| T7 | OK | /favicon.ico, que les navigateurs réclament : réponse vide (204) ; après les visites du navigateur et cette demande, aucune ligne favicon dans le journal d'accès que suit le stagiaire |
| T7 | OK | fin de T7 : stagiaire rétrogradé, nginx arrêté et désactivé, page de départ reposée, decouverte-admin verifier sans KO |
| T6 | OK | les 44 missions de GameShell v0.6.0 sont résolues par leur solution automatique sur la cible |
| T9 | OK | verrou dpkg tenu 75 s au lancement par une installation en cours : attente annoncée, rien n'est interrompu, puis bilan vert (129 s) |
| T9 | OK | verrou dpkg tenu par un processus qui n'installe rien et ignore l'arrêt demandé : le bootstrap l'arrête et finit par un bilan vert (53 s) |
| T9 | OK | horloge reculée de six mois : refus propre (code 1, message « Horloge système fausse ») |
| T9 | OK | horloge fausse : « sudo systemctl restart chrony » remet la cible à l'heure (essai 4 sur 30, écart 0 s) |
| T9 | OK | horloge corrigée : le bootstrap relancé donne un bilan vert (54 s) |
| TP | OK | la sonde du dépôt public en https réussit (contrôle préalable) |
| TP | OK | clone par https de l'étiquette publiée v3 : bilan vert, commit installé e58eaba (44 s) |
| T11 | OK | option --proxy, arbre de travail, cible propre : code de retour 0, bilan vert en 55 s, commit installé celui du cycle |
| T11 | OK | option --proxy, arbre de travail, cible propre : apt est passé par le proxy (51 requêtes réussies vers archive.ubuntu.com, 44 paquets téléchargés) |
| T11 | OK | option --proxy, arbre de travail, cible propre : aucun réglage de proxy laissé sur la machine (ni fichier, ni processus, ni systemd, ni session du stagiaire) |
| T11 | OK | option --proxy, arbre de travail, cible propre : mission 8, la session du stagiaire lit la page de http://localhost:8080 |
| T11 | OK | proxy dans l'environnement de root (HTTPS_PROXY seul), sans --proxy : repris pour wget, apt et git, bilan vert en 28 s, 4 requêtes réussies vers archive.ubuntu.com par le proxy |
| T11 | OK | sans proxy : refus propre (code 1), miroir et dépôt injoignables, le remède nomme --proxy, aucune cause inventée |
| T11 | OK | sans proxy : refus en 20 s, pour 90 s au plus |
| T11 | OK | proxy injoignable (mauvais port) : refus propre (code 1) en 1 s, 2 sonde(s) en échec, chacune suivie de « Cause probable : le proxy lui-même ne répond pas : vérifie son adresse et son port. » |
| T11 | OK | proxy qui refuse l'identifiant (407) : refus propre (code 1) en 1 s, 2 sonde(s) en échec, chacune suivie de « Cause probable : le proxy demande un identifiant, ou refuse celui qui est donné. » |
| T11 | OK | proxy qui refuse l'identifiant : 2 réponses 407 au journal du proxy, et le mot de passe donné n'est ni à l'écran ni dans le journal du bootstrap (adresse affichée sans identifiant) |
| T11 | OK | proxy qui interdit l'adresse du dépôt (403) : refus propre (code 1) en 0 s, 1 sonde(s) en échec, chacune suivie de « Cause probable : le proxy interdit cette adresse. » |
| T11 | OK | proxy qui interdit l'adresse du dépôt : le miroir, lui, est joint par le proxy |
| T11 | OK | proxy qui déchiffre le HTTPS : refus propre (code 1) en 0 s, 1 sonde(s) en échec, chacune suivie de « Cause probable : le proxy déchiffre le HTTPS et son certificat n'est pas connu de cette machine (docs/depannage.md, section 3). » |
| T11 | OK | proxy qui déchiffre le HTTPS : le miroir est joint, et le journal du proxy montre le certificat refusé par la cible |
| T11 | OK | proxy écrit en https:// : refus propre (code 2, message « Proxy refusé : attendu http://hote:port (http://, même pour du HTTPS). ») |
| T11 | OK | sans proxy, noms résolus et connexions sans réponse : refus propre (code 1) en 51 s, pour 90 s au plus, et le remède nomme --proxy |
| T11 | OK | après ces refus, la cible est intacte (ni dépôt, ni compte, ni git, ni ansible) |
| T11 | OK | proxy avec identifiant, exporté dans un shell root, cible propre : bilan vert en 46 s, 49 requêtes vers archive.ubuntu.com, 42 paquets et 2 tunnels vers github.com acceptés par le proxy, qui annonce Negotiate, NTLM et Basic (0 refus 407 pour git) |
| T11 | OK | proxy avec identifiant, exporté dans un shell root, cible propre : le mot de passe n'est dans rien de ce que le stagiaire peut lire, ni fichier ni journal du système (où il retrouve pourtant le témoin passé exprès par une commande sudo) |
| T11 | OK | proxy avec identifiant, exporté dans un shell root, cible propre : le mot de passe n'est ni à l'écran, ni dans le journal du bootstrap, ni dans un fichier ou un processus de la machine |
| T11 | OK | proxy avec identifiant, exporté dans un shell root, cible propre : aucun réglage de proxy laissé sur la machine (ni fichier, ni processus, ni systemd, ni session du stagiaire) |
| T11 | OK | proxy avec identifiant, exporté dans un shell root, cible propre : mission 8, la session du stagiaire lit la page de http://localhost:8080 |
| T11 | OK | dépôt public en https par l'option --proxy, second passage : sonde du dépôt réussie, étiquette v3 clonée, bilan vert en 23 s, commit installé e58eaba |
| T11 | OK | dépôt public en https par l'option --proxy, second passage : 2 tunnels CONNECT vers github.com:443 au journal du proxy (sonde, puis git) |
| T11 | OK | mise à jour automatique qui attend le réseau, verrou dpkg en main depuis 45 s : le bootstrap l'arrête (rien n'était en cours d'installation) et finit par un bilan vert en 81 s, par le proxy |
| T11 | OK | coupure d'Internet prouvée avant chacun des 11 cas (sonde directe du miroir en échec, la même réussie par le proxy) |
| T11 | OK | les proxys de lab ont tenu tout le test : 192 requêtes à leurs journaux, aucune erreur interne, arrêt propre |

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
  - le partage de connexion du téléphone : le poste puis la VM ont Internet, et le volume consommé par le bootstrap (environ 75 Mo sur le lab) ;
  - l'heure de la VM après une pause, puis après un arrêt complet et un démarrage ;
  - le retour à l'instantané.

  Juste après le contrôle de la section 5, avant tout essai de la chasse ou du serveur web, exporter la VM en `.ova` : c'est le plan B (`docs/jour-J.md`, section 9), lui-même non essayé. Un stagiaire promu, un serveur web démarré et les tickets d'un incident resteraient dans la VM exportée, et relancer le bootstrap ne les défait pas (pour les défaire à la main : `sudo decouverte-admin retrograder`, `sudo systemctl disable --now nginx`, `rm -r /home/stagiaire/tickets` dans la session du stagiaire, et `sudo decouverte-admin reset` pour la chasse). Le proxy n'est pas couvert par cette répétition.
- **Le poste du jour J** : VirtualBox déjà installé (et sa version) ou droits d'administrateur pour l'installer, processeur x64, virtualisation activée, et une VM qui démarre (`docs/jour-J.md`, section 1).
- **L'ISO sur le poste du jour J** : téléchargement et contrôle de l'empreinte SHA256.
- **Un vrai clavier AZERTY dans la VM** : les touches du mémo sont lues dans la définition de la disposition, et le tube a été tapé à l'écran par le moniteur de la VM, pas sur un clavier physique.
- **Le vrai proxy de l'entreprise**, seulement si le poste passe par le réseau de l'entreprise et non par le partage de connexion d'un téléphone : la section 3 de `docs/depannage.md` est essayée avec un proxy de lab (test T11 : proxy simple, proxy à mot de passe simple, refus et leurs lignes « Cause probable »), la sortie directe de la cible étant coupée. Ce proxy de lab annonce trois méthodes (Negotiate, NTLM, Basic) mais n'accepte que le mot de passe simple (Basic), et la cible le joint par une adresse, pas par un nom. Ne sont pas essayés :
  - un vrai proxy d'entreprise ;
  - l'authentification par la session Windows (NTLM, Kerberos) ;
  - l'installation du certificat d'un proxy qui déchiffre le HTTPS, et le moyen de faire entrer ce certificat dans la VM ;
  - la frappe au clavier des commandes du shell root, et l'historique de ce shell.
- **Les réponses à obtenir la veille**, dans ce même cas (`docs/depannage.md`, section 3, « Avant vendredi : les questions à poser ») : l'adresse et le port du proxy, en nom et en adresse IP ; s'il demande un identifiant, et de quel type ; s'il déchiffre le HTTPS ; si les quatre adresses de la liste s'ouvrent dans le navigateur du poste. Sans ces réponses, le chemin en ligne se découvre le matin même.
- **Le navigateur sous VirtualBox** : dans la session du stagiaire, l'entrée « Navigateur Web » du menu doit ouvrir une fenêtre, qui affiche sa page une fois le serveur web démarré. La boucle de test le joue sur un écran virtuel. Sur l'écran de la VM de test (Proxmox, installation minimale), cela a été déroulé une fois à la main : menu, ouverture du navigateur léger sur `http://localhost`, page affichée avec ses accents, touche F5. VirtualBox, sans accélération 3D, n'est pas essayé, et Firefox (installation complète) n'a été vu que sur l'écran virtuel. Si le navigateur ne s'affiche pas, la fiche se suit avec `curl`.
- **La deuxième partie avec un élève** : la fiche `less /srv/site/LISEZ-MOI.txt` et les deux tickets ont été relus par des relecteurs automatiques, pas par un élève, et la partie n'a pas été chronométrée. Le clic dans le menu, la frappe d'une adresse et la touche F5 du navigateur ne sont pas joués par la boucle de test : elle lance ce que lance l'entrée du menu. La barre d'adresse du navigateur léger déforme une adresse tapée vite : c'est pourquoi il s'ouvre de lui-même sur le site.
- **ISO hors ligne et image disque** (prévues par la spec) : non écrites. Le jour J passe par le partage de connexion d'un téléphone ; le secours sans réseau est la VM exportée de la répétition (`docs/jour-J.md`, section 9).

## Sorties réelles

### T1

```text
Journée découverte Linux : préparation de la machine
Journal complet : /var/log/decouverte-bootstrap.log

[1/8] Contrôles préalables
  OK  Système : ubuntu 26.04 amd64
  OK  Espace disque libre : 12481 Mo
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-30 00:53:12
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
  OK  Dépôt en place dans /opt/decouverte (commit ce85f6a).

[6/8] Configuration de la machine (quelques minutes)
  OK  Configuration appliquée (changed=45).

[7/8] Nettoyage
  OK  Fichiers temporaires supprimés, dépôt et journal réservés à root.

[8/8] Vérification
  OK  62 contrôles passés.

================ BILAN ================
OK  système
OK  paquets
OK  comptes
OK  gameshell
OK  ctf
OK  mémo
OK  site web
OK  incidents
Ansible : localhost                  : ok=59   changed=45   unreachable=0    failed=0    skipped=6    rescued=0    ignored=0   
Commit : ce85f6a    Durée : 0 min 55 s

BILAN : OK. La machine est prête. Ferme ta session : le stagiaire choisit son prénom sur l'écran de connexion.
```

### T10

```text
Scripts contrôlés : 56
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
  roles/incidents/files/decouverte-incidents
  roles/incidents/files/verif-incidents.sh
  roles/memo/files/accueil.sh
  roles/memo/files/aide
  roles/memo/files/verif-memo.sh
  roles/site_web/files/decouverte-site
  roles/site_web/files/site-stagiaire.sh
  roles/site_web/files/verif-site.sh
  tests/accueil/fichiers-du-stagiaire.sh
  tests/ctf-mecanique.sh
  tests/lib.sh
  tests/run-all.sh
  tests/site/navigateur.sh
  tests/site/reparer-etats.sh
  tests/site/taper.sh
  tests/solve.sh
  tests/t01-bootstrap.sh
  tests/t03-ctf.sh
  tests/t06-gameshell.sh
  tests/t07-site.sh
  tests/t09-prealables.sh
  tests/t10-qualite.sh
  tests/t11-proxy.sh
  tests/ta-accueil.sh
  tests/tl-reseau-lent.sh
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
--- fiche du site web et tickets des incidents
roles/incidents/files/tickets/ticket-1.txt : 2 commande(s) dans la solution
roles/incidents/files/tickets/ticket-2.txt : 3 commande(s) dans la solution
roles/site_web/files/LISEZ-MOI.txt : 13 commande(s) à taper
--- typographie
rien à signaler
--- référence publiée
bootstrap.sh clone par défaut : dépôt « Yaxton/Linux_Discovery4students », référence « v4 »
      8 raw.githubusercontent.com/Yaxton/Linux_Discovery4students/v4/bootstrap.sh
--- shellcheck 0.11.0
--- inventaire résolu par ansible.cfg
ANSIBLE_NOCOWS(/home/ubuntu/decouverte-linux/ansible.cfg) = True
CONFIG_FILE() = /home/ubuntu/decouverte-linux/ansible.cfg
DEFAULT_LOCAL_TMP(env: ANSIBLE_LOCAL_TEMP) = /home/ubuntu/decouverte-linux/dist/rapports/20261130-005205/.ansible/ansible-local-522839m1ucch9t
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

Passed: 0 failure(s), 0 warning(s) in 14 files processed of 44 encountered. Last profile that met the validation criteria was 'production'.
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
  OK  Horloge système : 2026-11-30 01:12:18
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
  OK  Horloge système : 2026-11-30 01:14:36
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
  OK  Dépôt en place dans /opt/decouverte (commit e58eaba).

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
Commit : e58eaba    Durée : 0 min 22 s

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
  OK  Espace disque libre : 12436 Mo
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-30 01:10:31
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
  OK  Dépôt en place dans /opt/decouverte (commit ce85f6a).

[6/8] Configuration de la machine (quelques minutes)
  OK  Configuration appliquée (changed=0).

[7/8] Nettoyage
  OK  Fichiers temporaires supprimés, dépôt et journal réservés à root.

[8/8] Vérification
  OK  62 contrôles passés.

================ BILAN ================
OK  système
OK  paquets
OK  comptes
OK  gameshell
OK  ctf
OK  mémo
OK  site web
OK  incidents
Ansible : localhost                  : ok=57   changed=0    unreachable=0    failed=0    skipped=8    rescued=0    ignored=0   
Commit : ce85f6a    Durée : 0 min 28 s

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
  OK  Horloge système : 2026-11-30 01:12:22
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
  OK  Horloge système : 2026-11-30 01:12:14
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
  OK  Espace disque libre : 12481 Mo
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-30 01:09:31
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
  OK  Dépôt en place dans /opt/decouverte (commit ce85f6a).

[6/8] Configuration de la machine (quelques minutes)
  OK  Configuration appliquée (changed=45).

[7/8] Nettoyage
  OK  Fichiers temporaires supprimés, dépôt et journal réservés à root.

[8/8] Vérification
  OK  62 contrôles passés.

================ BILAN ================
OK  système
OK  paquets
OK  comptes
OK  gameshell
OK  ctf
OK  mémo
OK  site web
OK  incidents
Ansible : localhost                  : ok=59   changed=45   unreachable=0    failed=0    skipped=6    rescued=0    ignored=0   
Commit : ce85f6a    Durée : 0 min 55 s

BILAN : OK. La machine est prête. Ferme ta session : le stagiaire choisit son prénom sur l'écran de connexion.

--- journal du proxy de lab pendant ce bootstrap (nombre, méthode, hôte, port, code)
    49  GET archive.ubuntu.com 80 200
     1  GET archive.ubuntu.com 80 304
     3  GET security.ubuntu.com 80 200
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
  OK  Horloge système : 2026-11-30 01:12:10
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
  OK  Horloge système : 2026-11-30 01:12:34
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
  OK  Horloge système : 2026-11-30 01:11:46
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
  OK  Horloge système : 2026-11-30 01:13:42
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
  OK  Dépôt en place dans /opt/decouverte (commit e58eaba).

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
Commit : e58eaba    Durée : 0 min 46 s

BILAN : OK. La machine est prête. Ferme ta session : le stagiaire choisit son prénom sur l'écran de connexion.

--- journal du proxy de lab pendant ce bootstrap (nombre, méthode, hôte, port, code)
     2  CONNECT github.com 443 200
    47  GET archive.ubuntu.com 80 200
     1  GET archive.ubuntu.com 80 304
     3  GET security.ubuntu.com 80 200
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
  OK  Horloge système : 2026-11-30 01:16:36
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
  OK  Dépôt en place dans /opt/decouverte (commit ce85f6a).

[6/8] Configuration de la machine (quelques minutes)
  OK  Configuration appliquée (changed=45).

[7/8] Nettoyage
  OK  Fichiers temporaires supprimés, dépôt et journal réservés à root.

[8/8] Vérification
  OK  62 contrôles passés.

================ BILAN ================
OK  système
OK  paquets
OK  comptes
OK  gameshell
OK  ctf
OK  mémo
OK  site web
OK  incidents
Ansible : localhost                  : ok=59   changed=45   unreachable=0    failed=0    skipped=6    rescued=0    ignored=0   
Commit : ce85f6a    Durée : 1 min 21 s

BILAN : OK. La machine est prête. Ferme ta session : le stagiaire choisit son prénom sur l'écran de connexion.
```

### T2

```text
Journée découverte Linux : préparation de la machine
Journal complet : /var/log/decouverte-bootstrap.log

[1/8] Contrôles préalables
  OK  Système : ubuntu 26.04 amd64
  OK  Espace disque libre : 12435 Mo
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-30 00:54:07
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
  OK  Dépôt en place dans /opt/decouverte (commit ce85f6a).

[6/8] Configuration de la machine (quelques minutes)
  OK  Configuration appliquée (changed=0).

[7/8] Nettoyage
  OK  Fichiers temporaires supprimés, dépôt et journal réservés à root.

[8/8] Vérification
  OK  62 contrôles passés.

================ BILAN ================
OK  système
OK  paquets
OK  comptes
OK  gameshell
OK  ctf
OK  mémo
OK  site web
OK  incidents
Ansible : localhost                  : ok=57   changed=0    unreachable=0    failed=0    skipped=8    rescued=0    ignored=0   
Commit : ce85f6a    Durée : 0 min 28 s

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
    | missions/02-labyrinthe/salle-5/couloir-b/porte-3/tresor.txt
    | Tu as trouvé le trésor du labyrinthe !
    | Le code de la mission 2 est : <code masqué>
OK  mission 2 : code trouvé puis validé
=== mission 3 (03-journal) : commandes de l'indice 3
    $ grep ALERTE /var/log/decouverte/serveur.log
    | 2026-12-01 19:28:18 ALERTE connexion de l'ancien administrateur. Voici son code : <code masqué>
OK  mission 3 : code trouvé puis validé
=== mission 4 (04-comptage) : commandes de l'indice 3
    $ grep ERREUR /var/log/decouverte/serveur.log | wc -l
    | 339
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
    | espion      5420  0.0  0.1  10272  4264 ?        Ss   00:53   0:00 bash /usr/local/lib/decouverte/espion --code-secret=<code masqué>
    | espion      5444  0.0  0.1  16244  7544 ?        S    00:53   0:00 sleep 3600
    | stagiai+   13360  0.0  0.0  10272  3976 ?        S    00:55   0:00 bash -c ps aux | grep espion
    | stagiai+   13362  0.0  0.0   9256  2700 ?        S    00:55   0:00 grep espion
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
espion      5420  0.0  0.1  10272  4264 ?        Ss   00:53   0:00 bash /usr/local/lib/decouverte/espion --code-secret=<code masqué>
espion      5444  0.0  0.1  16244  7544 ?        S    00:53   0:00 sleep 3600
root       13671  0.0  0.1  15060  6516 ?        Ss   00:55   0:00 sudo su - stagiaire -c PILOTE_COLONNES=80 python3 /tmp/decouverte-tests/pilote-pty.py /home/stagiaire /tmp/decouverte-tests/espion.scenario -- bash
root       13673  0.0  0.1  13696  5804 ?        S    00:55   0:00 su - stagiaire -c PILOTE_COLONNES=80 python3 /tmp/decouverte-tests/pilote-pty.py /home/stagiaire /tmp/decouverte-tests/espion.scenario -- bash
stagiai+   13675 10.0  0.3  22832 12512 ?        Ss   00:55   0:00 python3 /tmp/decouverte-tests/pilote-pty.py /home/stagiaire /tmp/decouverte-tests/espion.scenario -- bash
stagiai+   13751  0.0  0.0   9256  2656 pts/0    S+   00:55   0:00 grep --color=auto espion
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
2 fichier:/home/stagiaire/missions/02-labyrinthe/salle-5/couloir-b/porte-3/tresor.txt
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
2 fichier:/home/stagiaire/missions/02-labyrinthe/salle-5/couloir-b/porte-3/tresor.txt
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
  OK  Espace disque libre : 12436 Mo
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-30 00:57:40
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
  OK  Dépôt en place dans /opt/decouverte (commit ce85f6a).

[6/8] Configuration de la machine (quelques minutes)
  OK  Configuration appliquée (changed=3).

[7/8] Nettoyage
  OK  Fichiers temporaires supprimés, dépôt et journal réservés à root.

[8/8] Vérification
  OK  62 contrôles passés.

================ BILAN ================
OK  système
OK  paquets
OK  comptes
OK  gameshell
OK  ctf
OK  mémo
OK  site web
OK  incidents
Ansible : localhost                  : ok=57   changed=3    unreachable=0    failed=0    skipped=8    rescued=0    ignored=0   
Commit : ce85f6a    Durée : 0 min 32 s

BILAN : OK. La machine est prête. Ferme ta session : le stagiaire choisit son prénom sur l'écran de connexion.
```

### T5-liens

```text
domaine piégé : fichier lien lien lien lien lien 
/home/stagiaire/.profile: ligne 15: /home/stagiaire/.bashrc: Permission non accordée
site piégé : lien /etc/sudoers.d lien lien
root avant : 198afc9ef7febae4
decouverte-admin etat : code 0
decouverte-admin etat : aucun code affiché
sudo indice : Cette commande se lance depuis le compte du stagiaire. (code 3)
root après : 198afc9ef7febae4
domaine refait : fichier fichier fichier dossier fichier fichier 
site refait : lien /srv/site fichier lien ; fiche : stagiaire 644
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
BILAN : 62 OK, 0 KO
```

### T5-redemarrage

```text
--- avant le redémarrage
espion.service actif=active lance_au_demarrage=enabled
vitrine.service actif=active lance_au_demarrage=enabled
nginx.service actif=inactive lance_au_demarrage=disabled
apt-daily.timer actif=inactive lance_au_demarrage=disabled
apt-daily-upgrade.timer actif=inactive lance_au_demarrage=disabled
processus espion : 1
port 8080 : 200
port 80 : 000
fichiers : 8bfdc38911069837421e16023ced315d5a41bea0f2747bdbb11223f29ccfa24b
groupes de stagiaire : stagiaire adm
--- après le redémarrage
espion.service actif=active lance_au_demarrage=enabled
vitrine.service actif=active lance_au_demarrage=enabled
nginx.service actif=inactive lance_au_demarrage=disabled
apt-daily.timer actif=inactive lance_au_demarrage=disabled
apt-daily-upgrade.timer actif=inactive lance_au_demarrage=disabled
processus espion : 1
port 8080 : 200
port 80 : 000
fichiers : 8bfdc38911069837421e16023ced315d5a41bea0f2747bdbb11223f29ccfa24b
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
OK  site web : le paquet nginx est installé
OK  site web : la configuration de nginx est valide
OK  site web : nginx n'écoute que sur la machine elle-même (127.0.0.1, port 80)
OK  site web : le site par défaut de nginx est retiré
OK  site web : la racine du site /srv/site appartient au stagiaire
OK  site web : le stagiaire peut lire le journal d'accès de nginx
OK  site web : la commande de mise en place du site est réservée à root
OK  site web : la fiche et la page de départ modèles sont installées
OK  incidents : la commande des incidents est réservée à root
OK  incidents : les tickets des incidents 1 et 2 sont installés
BILAN : 62 OK, 0 KO
```

### T5-reparation

```text
--- decouverte-admin verifier, missions abîmées
KO  ctf : niveau 1 (cachette) : matériel en place et empreinte cohérente
KO  ctf : niveau 2 (labyrinthe) : matériel en place et empreinte cohérente
KO  ctf : niveau 5 (coffre) : matériel en place et empreinte cohérente
KO  ctf : niveau 7 (espion) : matériel en place et empreinte cohérente
BILAN : 58 OK, 4 KO
--- decouverte-ctf installer
MODIFIE
--- decouverte-admin verifier, après remise en place
BILAN : 62 OK, 0 KO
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
    | missions/02-labyrinthe/salle-3/couloir-e/porte-1/tresor.txt
    | Tu as trouvé le trésor du labyrinthe !
    | Le code de la mission 2 est : <code masqué>
OK  mission 2 : code trouvé puis validé
=== mission 3 (03-journal) : commandes de l'indice 3
    $ grep ALERTE /var/log/decouverte/serveur.log
    | 2026-12-02 10:51:45 ALERTE connexion de l'ancien administrateur. Voici son code : <code masqué>
OK  mission 3 : code trouvé puis validé
=== mission 4 (04-comptage) : commandes de l'indice 3
    $ grep ERREUR /var/log/decouverte/serveur.log | wc -l
    | 200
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
    | espion     11618  0.0  0.1  10272  4160 ?        Ss   00:58   0:00 bash /usr/local/lib/decouverte/espion --code-secret=<code masqué>
    | espion     11637  0.0  0.1  16244  7504 ?        S    00:58   0:00 sleep 3600
    | stagiai+   12482  0.0  0.0  10272  3976 ?        S    00:58   0:00 bash -c ps aux | grep espion
    | stagiai+   12484  0.0  0.0   9256  2648 ?        S    00:58   0:00 grep espion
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

     _________________________________________________________
    /\                                                        \
(O)===)><><><><><><><><><><><><><><><><><><><><><><><><><><><><)==(O)
    \/''''''''''''''''''''''''''''''''''''''''''''''''''''''''/
    (                                                        (
     )  Bienvenue dans GameShell !                            )
    (                                                        (
     )  Utiliser et gérer un ordinateur avec un système       )
    (   d'exploitation de type Unix (comme Linux, BSD        (
     )  ou macOS) demande l'utilisation d'une interface       )
    (   en ligne de commande appelée "shell". Dans ce        (
     )  jeu vous allez apprendre à utiliser le shell au       )
    (   travers de diverses missions impliquant des tâches   (
     )  habituelles comme :                                   )
    (     - créer des répertoires,                           (
     )    - créer, éditer ou visualiser des fichiers,         )
    (     - chercher les fichiers satisfaisant certains      (
     )      critères,                                         )
    (     - lancer ou arrêter des programmes,                (
     )    - etc.                                              )
    (                                                        (
     )  Durant votre aventure il vous sera demandé de         )
[Appuyer sur la barre d'espace pour continuer, 'q' pour quitter.]
[pilote] touche : espace
    (   vous rendre dans des lieux, d'interagir avec des     (
     )  personnages, et de trouver des objets. Cependant,     )
    (   gardez à l'esprit que tous ces éléments du jeu       (
     )  font référence à des concepts standards : des         )
    (   répertoires, des programmes, et des fichiers (avec   (
     )  un contenu qui peut être aléatoire). Ainsi, par       )
    (   exemple :                                            (
     )    - "construire une hutte" signifie créer un          )
    (       dossier "Hutte",                                 (
     )    - "mettre la pièce dans le coffre" signifie         )
    (       déplacer un fichier "piece" dans un répertoire   (
     )      "Coffre".                                         )
    (                                                        (
    /\''''''''''''''''''''''''''''''''''''''''''''''''''''''''\
(O)===)><><><><><><><><><><><><><><><><><><><><><><><><><><><><)==(O)
    \/________________________________________________________/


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

      _____________________________________________________
    / \                                                    \.
   |   | Objectif                                          |.
    \_ | ========                                          |.
       |                                                   |.
       | Allez dans la cave du château.                    |.
       |                                                   |.
       |                                                   |.
       | Objectif secondaire                               |.
       | -------------------                               |.
       |                                                   |.
       | Apprenez à faire la différence entre ``cd -`` et  |.
       | ``cd ..``.                                        |.
       |                                                   |.
       |                                                   |.
       | Commandes utiles                                  |.
       | ================                                  |.
       |                                                   |.
       | cd -                                              |.
       |   Retourne dans le lieu précédent.                |.
       |                                                   |.
       | cd ..                                             |.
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

     ______________________________________________________________________________________________________________________________________
()==(                                                                                                                                     (@==()
     '_____________________________________________________________________________________________________________________________________'|
       |                                                                                                                                    |
       | Bienvenue dans GameShell !                                                                                                         |
       |                                                                                                                                    |
       | Utiliser et gérer un ordinateur avec un système d'exploitation de type Unix (comme Linux, BSD ou macOS) demande l'utilisation      |
       | d'une interface en ligne de commande appelée "shell". Dans ce jeu vous allez apprendre à utiliser le shell au travers de diverses  |
       | missions impliquant des tâches habituelles comme :                                                                                 |
       |   - créer des répertoires,                                                                                                         |
       |   - créer, éditer ou visualiser des fichiers,                                                                                      |
       |   - chercher les fichiers satisfaisant certains critères,                                                                          |
       |   - lancer ou arrêter des programmes,                                                                                              |
       |   - etc.                                                                                                                           |
       |                                                                                                                                    |
       | Durant votre aventure il vous sera demandé de vous rendre dans des lieux, d'interagir avec des personnages, et de trouver des      |
       | objets. Cependant, gardez à l'esprit que tous ces éléments du jeu font référence à des concepts standards : des répertoires, des   |
       | programmes, et des fichiers (avec un contenu qui peut être aléatoire). Ainsi, par exemple :                                        |
       |   - "construire une hutte" signifie créer un dossier "Hutte",                                                                      |
       |   - "mettre la pièce dans le coffre" signifie déplacer un fichier "piece" dans un répertoire "Coffre".                             |
     __)____________________________________________________________________________________________________________________________________|
()==(                                                                                                                                      (@==()
     '-------------------------------------------------------------------------------------------------------------------------------------'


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

### T7-avant-promotion

```text
$ sudo systemctl start nginx
sudo: I'm sorry stagiaire. I'm afraid I can't do that
```

### T7-depart

```text
nginx : inactive disabled
paquet nginx : installed
prises en écoute sur le port 80 : 0
racine : stagiaire:stagiaire 755
raccourci : /srv/site
page : stagiaire 644
titre : <h1>Alex vous souhaite la bienvenue !</h1>
fiche : identique au modèle
journal : lisible par le stagiaire
lignes de plus de 79 colonnes : 0
lignes lues : 378
```

### T7-ecoute

```text
prises en écoute sur le port 80 : 127.0.0.1:80
par l'adresse du réseau (<adresse du lab>) : code 000
par 127.0.0.1 : code 200 ; par localhost : code 200
```

### T7-favicon

```text
/favicon.ico : code 204
lignes du journal d'accès : 48
dont lignes favicon : 0
```

### T7-fiche-demarrage

```text
session ouverte avant la promotion
$ systemctl status nginx
○ nginx.service - A high performance web server and a reverse proxy server
     Loaded: loaded (/usr/lib/systemd/system/nginx.service; disabled; preset: enabled)
     Active: inactive (dead)
       Docs: man:nginx(8)
$ sudo systemctl start nginx
[sudo: authenticate] Mot de passe : 
$ systemctl status nginx
● nginx.service - A high performance web server and a reverse proxy server
     Loaded: loaded (/usr/lib/systemd/system/nginx.service; disabled; preset: enabled)
     Active: active (running) since Mon 2026-11-30 01:00:48 CET; 6ms ago
 Invocation: 7fa1db45c5d74e11988e3e792578effe
       Docs: man:nginx(8)
    Process: 39260 ExecStartPre=/usr/sbin/nginx -t -q -g daemon on; master_process on; (code=exited, status=0/SUCCESS)
    Process: 39262 ExecStart=/usr/sbin/nginx -g daemon on; master_process on; (code=exited, status=0/SUCCESS)
   Main PID: 39263 (nginx)
      Tasks: 3 (limit: 3675)
     Memory: 3.2M (peak: 3.2M)
        CPU: 14ms
     CGroup: /system.slice/nginx.service
             ├─39263 "nginx: master process /usr/sbin/nginx -g daemon on; master_process on;"
             ├─39264 "nginx: worker process"
             └─39265 "nginx: worker process"

nov. 30 01:00:48 cible systemd[1]: Starting nginx.service - A high performance web server and a reverse proxy server...
nov. 30 01:00:48 cible systemd[1]: Started nginx.service - A high performance web server and a reverse proxy server.
$ sudo systemctl enable nginx
[sudo: authenticate] Mot de passe : 
Synchronizing state of nginx.service with SysV service script with /usr/lib/systemd/systemd-sysv-install.
Executing: /usr/lib/systemd/systemd-sysv-install enable nginx
Created symlink '/etc/systemd/system/multi-user.target.wants/nginx.service' -> '/usr/lib/systemd/system/nginx.service'.
```

### T7-fin

```text
OK  Site remis en état (http://localhost répond, code 200). Ce qui a été fait :
    - page de départ posée : index.html manquait
OK  stagiaire n'a plus le grade d'administrateur.
nginx : inactive disabled
groupes de stagiaire : stagiaire adm
BILAN : 62 OK, 0 KO
```

### T7-incident-1

```text
OK  Incident 1 lancé. Le ticket du client est chez le stagiaire.
    Dis-lui de taper :
        cd
        less tickets/ticket-1.txt
    Ni la panne ni sa solution ne sont écrites ici : il lit cet écran.
    Tu les trouves dans docs/jour-J.md (solution aussi en bas du ticket).
    S'il reste bloqué, la commande qui remet le site en état y est aussi.
code 0
--- symptôme constaté par le stagiaire : code 000 (attendu : 000)
--- ticket tickets/ticket-1.txt, identique au modèle, propriétaire : stagiaire
--- decouverte-admin verifier pendant la panne : BILAN : 62 OK, 0 KO
--- le stagiaire tape la solution de son ticket
$ sudo systemctl start nginx
[sudo: authenticate] Mot de passe : 
$ curl http://localhost
  % Total    % Received % Xferd  Average Speed  Time    Time    Time   Current
                                 Dload  Upload  Total   Spent   Left   Speed
  0      0   0      0   0      0      0      0                              0100    358 100    358   0      0 805.5k      0                              0100    358 100    358   0      0 649.8<p>Ligne ajoutée avec nano par le test T7.</p>
<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<title>Mon premier site web</title>
</head>
<body>
<h1>Alex vous souhaite la bienvenue !</h1>
<p>Ceci est mon premier site web. Il tourne sur une machine Linux.</p>
<p>Cette page est toute neuve : je vais bientôt la modifier.</p>
</body>
</html>
k      0                              0100    358 100    358   0      0 588.5k      0                              0
--- après la correction : code 200, droits de la page 644, nginx active enabled 3148
```

### T7-incident-2

```text
OK  Incident 2 lancé. Le ticket du client est chez le stagiaire.
    Dis-lui de taper :
        cd
        less tickets/ticket-2.txt
    Ni la panne ni sa solution ne sont écrites ici : il lit cet écran.
    Tu les trouves dans docs/jour-J.md (solution aussi en bas du ticket).
    S'il reste bloqué, la commande qui remet le site en état y est aussi.
code 0
--- symptôme constaté par le stagiaire : code 403 (attendu : 403)
--- ticket tickets/ticket-2.txt, identique au modèle, propriétaire : stagiaire
--- decouverte-admin verifier pendant la panne : BILAN : 62 OK, 0 KO
--- le stagiaire tape la solution de son ticket
$ chmod 644 /srv/site/index.html
$ ls -l /srv/site
total 12
-rw-r--r-- 1 stagiaire stagiaire 4774 Nov 30 00:58 LISEZ-MOI.txt
-rw-r--r-- 1 stagiaire stagiaire  358 Nov 30 01:00 index.html
$ curl http://localhost
<p>Ligne ajoutée avec nano par le test T7.</p>
<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<title>Mon premier site web</title>
</head>
<body>
<h1>Alex vous souhaite la bienvenue !</h1>
<p>Ceci est mon premier site web. Il tourne sur une machine Linux.</p>
<p>Cette page est toute neuve : je vais bientôt la modifier.</p>
</body>
</html>
  % Total    % Received % Xferd  Average Speed  Time    Time    Time   Current
                                 Dload  Upload  Total   Spent   Left   Speed
  0      0   0      0   0      0      0      0                              0100    358 100    358   0      0 891.8k      0                              0100    358 100    358   0      0 790.9k      0                              0100    358 100    358   0      0 716.4k      0                              0
--- après la correction : code 200, droits de la page 644, nginx active enabled 3148
```

### T7-incidents-refus

```text
--- incident 2 alors que le serveur est arrêté
KO  Incident 2 non lancé : le site ne marche pas en ce moment
    (http://localhost répond avec le code 000 au lieu de 200).
    Un incident se lance sur un site en état. Remets-le d'abord en état :
        sudo decouverte-admin reparer
incident 2 : code 1
droits de la page : 644
--- numéro inconnu, puis sans numéro
Numéro d'incident attendu : sudo decouverte-admin incident 1   (ou 2)
incident 3 : code 2
Numéro d'incident attendu : sudo decouverte-admin incident 1   (ou 2)
sans numéro : code 2
--- état du site vu par l'encadrant
Site web  : serveur démarré, lancé au démarrage, http://localhost répond 200
```

### T7-journal

```text

  Bonjour Alex ! Bienvenue dans le terminal de ta machine Linux.

  Tab           complète ce que tu tapes (touche à deux flèches, à gauche du A)
  Flèche haut   rappelle la commande précédente
  Ctrl+C        arrête une commande qui ne répond plus
  aide          affiche le mémo des commandes
  gameshell     lance le jeu du matin       mission   lance la chasse aux codes

stagiaire@cible:~$ 
[pilote] taper : tail -f /var/log/nginx/access.log
tail -f /var/log/nginx/access.log
127.0.0.1 - - [30/Nov/2026:01:00:49 +0100] "GET / HTTP/1.1" 200 310 "-" "curl/8.18.0"
127.0.0.1 - - [30/Nov/2026:01:00:50 +0100] "GET / HTTP/1.1" 200 310 "-" "curl/8.18.0"
127.0.0.1 - - [30/Nov/2026:01:00:50 +0100] "GET / HTTP/1.1" 200 310 "-" "curl/8.18.0"
127.0.0.1 - - [30/Nov/2026:01:00:55 +0100] "GET / HTTP/1.1" 200 358 "-" "curl/8.18.0"
127.0.0.1 - - [30/Nov/2026:01:00:59 +0100] "GET /?visite-en-direct-t7 HTTP/1.1" 200 358 "-" "curl/8.18.0"

[pilote] touche : ctrl-c
^C
stagiaire@cible:~$ 
[pilote] taper : exit
exit
exit
```

### T7-nano

```text

  Bonjour Alex ! Bienvenue dans le terminal de ta machine Linux.

  Tab           complète ce que tu tapes (touche à deux flèches, à gauche du A)
  Flèche haut   rappelle la commande précédente
  Ctrl+C        arrête une commande qui ne répond plus
  aide          affiche le mémo des commandes
  gameshell     lance le jeu du matin       mission   lance la chasse aux codes

stagiaire@cible:~$ 
[pilote] taper : cd
cd
stagiaire@cible:~$ 
[pilote] taper : cd site
cd site
stagiaire@cible:~/site$ 
[pilote] taper : nano index.html
nano index.html
[ Lecture... ][ Lecture de 12 lignes ]  GNU nano 8.7.1                      index.html                                ^G Aide^O Écrire    ^F Chercher  ^K Couper    ^T Exécuter  ^C Emplacement^X Quitter   ^R Lire fich.^\ Remplacer ^U Coller    ^J Justifier ^/ Aller ligne<!DOCTYPE html><html lang="fr"><head><meta charset="utf-8"><title>Mon premier site web</title></head><body><h1>Alex vous souhaite la bienvenue !</h1><p>Ceci est mon premier site web. Il tourne sur une machine Linux.</p><p>Cette page est toute neuve : je vais bientôt la modifier.</p></body></html>
[pilote] ecrire : <p>Ligne ajoutée avec nano par le test T7.</p>

[pilote] touche : retour
*78M<p>Ligne ajoutée avec nano par le test T7.</p>
[pilote] touche : ctrl-o
   M-D Format DOS  M-A Ajout (à la M-B Copie de séc^T ParcourirC Annuler      M-M Format Mac  M-P Ajout (au dé^Q Abandonner l'espaceÉcrire dans un fichier: index.html                                              
[pilote] touche : retour
 [ Écriture... ] [ 13 lignes écrites ]^O Écrire    ^F Chercher  ^K Couper    ^T Exécuter  ^C EmplacementX Quitter   ^R Lire fich.^\ Remplacer ^U Coller    ^J Justifier ^/ Aller ligne
[pilote] touche : ctrl-x
stagiaire@cible:~/site$ 
[pilote] taper : exit
exit
exit
```

### T7-navigateur

```text
/usr/bin/xvfb-run
navigateurs installés : /snap/bin/firefox /usr/bin/firefox
entrée du menu : Name[fr]=Navigateur Web 1
session Xfce : démarrée
DESKTOP_SESSION=xubuntu
XDG_CONFIG_DIRS=/etc/xdg/xdg-xubuntu:/etc/xdg
XDG_CURRENT_DESKTOP=XFCE
capture du menu : /tmp/t7-menu.xwd
$ gtk-launch xfce4-web-browser http://localhost
commande : code 0
attente de la visite 1 : 4 s
$ gtk-launch xfce4-web-browser http://localhost
commande : code 0
attente de la visite 2 : 2 s
capture : /tmp/t7-navigateur.xwd
--- programmes lancés avec l'adresse du site
10440 /snap/firefox/8763/usr/lib/firefox/firefox http://localhost
--- visites de navigateur dans le journal d'accès
127.0.0.1 - - [30/Nov/2026:01:02:21 +0100] "GET / HTTP/1.1" 200 244 "-" "Mozilla/5.0 (X11; Ubuntu; Linux x86_64; rv:154.0) Gecko/20100101 Firefox/154.0"
127.0.0.1 - - [30/Nov/2026:01:02:28 +0100] "GET / HTTP/1.1" 200 244 "-" "Mozilla/5.0 (X11; Ubuntu; Linux x86_64; rv:154.0) Gecko/20100101 Firefox/154.0"
1280 x 800 pixels, 47954 octets
écran virtuel relevé : T7-navigateur.png
1280 x 800 pixels, 454868 octets
écran virtuel relevé : T7-menu.png
```

### T7-page-modifiee

```text
$ curl http://localhost
<p>Ligne ajoutée avec nano par le test T7.</p>
<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<title>Mon premier site web</title>
</head>
<body>
<h1>Alex vous souhaite la bienvenue !</h1>
<p>Ceci est mon premier site web. Il tourne sur une machine Linux.</p>
<p>Cette page est toute neuve : je vais bientôt la modifier.</p>
</body>
</html>
```

### T7-page

```text
$ curl http://localhost
<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<title>Mon premier site web</title>
</head>
<body>
<h1>Alex vous souhaite la bienvenue !</h1>
<p>Ceci est mon premier site web. Il tourne sur une machine Linux.</p>
<p>Cette page est toute neuve : je vais bientôt la modifier.</p>
</body>
</html>
```

### T7-promotion

```text
OK  stagiaire a maintenant le grade d'administrateur (groupe sudo).
    sudo lui demandera son propre mot de passe.

    La suite de sa journée : « ton premier serveur web ».
    Tout est expliqué dans une fiche. Pour la lire, il tape dans son terminal :
        less /srv/site/LISEZ-MOI.txt
    À la fin de sa fiche, il t'appelle pour te montrer son site.
    Provoque alors une première panne, dans un terminal à part :
        sudo decouverte-admin incident 1
code 0
groupes : stagiaire adm sudo
```

### T7-redemarrage

```text
identifiant de démarrage avant : 1ddd9c22-c12d-41c8-9290-4bf9d9472dbf ; après : 503d9597-647e-4151-96e9-1f58986a6ab3
nginx après le redémarrage : active enabled 1332 ; http://localhost : code 200
page avant : bb3d4786849d359039ec6fefdd908b7496247080a05b32b52d95dd5a589b9b94  site/index.html
page après : bb3d4786849d359039ec6fefdd908b7496247080a05b32b52d95dd5a589b9b94  site/index.html
```

### T7-reparer

```text
état de départ : active enabled, code 200, page fichier stagiaire 644, raccourci /srv/site, tickets dossier stagiaire
root avant : 1a8a2363d6c0b87f

=== 1. Serveur arrêté et désactivé
abîmé : inactive disabled, code 000, page fichier stagiaire 644, raccourci /srv/site, tickets dossier stagiaire
OK  Site remis en état (http://localhost répond, code 200). Ce qui a été fait :
    - nginx activé : il se lancera à chaque démarrage de la machine
    - nginx démarré par son service : il était arrêté
reparer : code 0
OK  serveur arrêté et désactivé : de nouveau démarré et activé

=== 2. Page sans aucun droit (000)
abîmé : active enabled, code 403, page fichier stagiaire 0, raccourci /srv/site, tickets dossier stagiaire
OK  Site remis en état (http://localhost répond, code 200). Ce qui a été fait :
    - droits de index.html remis (644) : le serveur web peut la lire
reparer : code 0
OK  page en 000 : de nouveau lisible
OK  page en 000 : son contenu est gardé

=== 3. Page effacée
abîmé : active enabled, code 403, page absent , raccourci /srv/site, tickets dossier stagiaire
OK  Site remis en état (http://localhost répond, code 200). Ce qui a été fait :
    - page de départ posée : index.html manquait
reparer : code 0
OK  page effacée : le site répond de nouveau
OK  page effacée : la page de départ est reposée, au prénom du stagiaire

=== 4. Raccourci « site » remplacé par un fichier
abîmé : active enabled, code 200, page fichier stagiaire 644, raccourci , tickets dossier stagiaire ; site : fichier
OK  Site remis en état (http://localhost répond, code 200). Ce qui a été fait :
    - « site » n'était plus le raccourci : gardé (site.ancien.0)
    - raccourci site posé dans le dossier personnel, vers /srv/site
reparer : code 0
OK  raccourci remplacé par un fichier : le raccourci est reposé
OK  raccourci remplacé par un fichier : le fichier est gardé sous un autre nom

=== 5. Dossier tickets remplacé par un lien vers un dossier de root
abîmé : active enabled, code 200, page fichier stagiaire 644, raccourci /srv/site, tickets lien stagiaire
OK  Site remis en état (http://localhost répond, code 200). Ce qui a été fait :
    - « tickets » était un lien : retiré
    - dossier tickets créé dans le dossier personnel
reparer : code 0
OK  tickets remplacé par un lien vers /etc/sudoers.d : de nouveau un dossier du stagiaire

=== 6. Le même lien, puis un incident : le ticket ne part pas chez root
OK  Incident 1 lancé. Le ticket du client est chez le stagiaire.
    Dis-lui de taper :
        cd
        less tickets/ticket-1.txt
    Ni la panne ni sa solution ne sont écrites ici : il lit cet écran.
    Tu les trouves dans docs/jour-J.md (solution aussi en bas du ticket).
    S'il reste bloqué, la commande qui remet le site en état y est aussi.
incident 1 : code 0
OK  incident lancé avec ce lien : le ticket est dans un vrai dossier du stagiaire, rien chez root
OK  Site remis en état (http://localhost répond, code 200). Ce qui a été fait :
    - nginx démarré par son service : il était arrêté
reparer : code 0
OK  après cet incident : site remis en état

=== 7. Page créée avec sudo : elle appartient à root
abîmé : active enabled, code 200, page fichier root 644, raccourci /srv/site, tickets dossier stagiaire
OK  Site remis en état (http://localhost répond, code 200). Ce qui a été fait :
    - index.html, créé par un autre compte : rendu au stagiaire, contenu gardé
reparer : code 0
OK  page créée avec sudo : elle redevient un fichier du stagiaire
OK  page créée avec sudo : son contenu est gardé

=== 8. nginx lancé à la main, hors de son service
abîmé : inactive enabled, code 200, page fichier stagiaire 644, raccourci /srv/site, tickets dossier stagiaire ; nginx de root : 1
    Job for nginx.service failed because the control process exited with error code.
    See "systemctl status nginx.service" and "journalctl -xeu nginx.service" for details.
sudo systemctl start nginx : code 1 ; service failed
    KO  Incident 1 non lancé : le site répond, mais le service nginx
        n'est pas démarré. Un serveur a sans doute été lancé à la main.
        Un incident se lance sur un site en état. Remets-le d'abord en état :
            sudo decouverte-admin reparer
incident 1 : code 1
OK  nginx hors de son service : un incident est refusé, et renvoie à reparer
OK  Site remis en état (http://localhost répond, code 200). Ce qui a été fait :
    - un nginx lancé à la main, hors de son service, a été arrêté
    - nginx démarré par son service : il était arrêté
reparer : code 0
OK  nginx hors de son service : il est arrêté, puis le service démarre et sert le site
OK  nginx hors de son service : il ne reste que le nginx du service

=== 9. Tout à la fois, avec des pièges
abîmé : inactive disabled, code 000, page lien stagiaire 777, raccourci , tickets lien stagiaire ; racine : stagiaire 0
OK  tout à la fois : decouverte-admin verifier ne signale aucun KO (rien de cela n'est garanti par le provisioning)
OK  Site remis en état (http://localhost répond, code 200). Ce qui a été fait :
    - droits du dossier /srv/site remis (755) : le serveur web y entre
    - index.html était un lien : retiré
    - page de départ posée : index.html manquait
    - fiche LISEZ-MOI.txt posée dans /srv/site
    - « site » n'était plus le raccourci : gardé (site.ancien.1)
    - raccourci site posé dans le dossier personnel, vers /srv/site
    - « tickets » était un lien : retiré
    - dossier tickets créé dans le dossier personnel
    - nginx activé : il se lancera à chaque démarrage de la machine
    - nginx démarré par son service : il était arrêté
reparer : code 0
OK  tout à la fois : site remis en état
OK  tout à la fois : fiche reposée, page de départ reposée, dossier du stagiaire gardé à part

=== 10. Rien d'abîmé
OK  Rien à réparer : le site est en état (http://localhost répond, code 200).
reparer : code 0
OK  rien d'abîmé : reparer le dit et ne change rien

root après : 1a8a2363d6c0b87f
BILAN des états abîmés : 19 OK, 0 KO
```

### T7-second-bootstrap-etat

```text
avant : bb3d4786849d359039ec6fefdd908b7496247080a05b32b52d95dd5a589b9b94  site/index.html 6394b3885f46257cadfa3b2b35c3360c726e297abef58076cd1c035737c5d0d5  site/LISEZ-MOI.txt /srv/site 39263 active enabled
après : bb3d4786849d359039ec6fefdd908b7496247080a05b32b52d95dd5a589b9b94  site/index.html 6394b3885f46257cadfa3b2b35c3360c726e297abef58076cd1c035737c5d0d5  site/LISEZ-MOI.txt /srv/site 39263 active enabled
```

### T7-second-bootstrap

```text
Journée découverte Linux : préparation de la machine
Journal complet : /var/log/decouverte-bootstrap.log

[1/8] Contrôles préalables
  OK  Système : ubuntu 26.04 amd64
  OK  Espace disque libre : 12434 Mo
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-30 01:01:00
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
  OK  Dépôt en place dans /opt/decouverte (commit ce85f6a).

[6/8] Configuration de la machine (quelques minutes)
  OK  Configuration appliquée (changed=0).

[7/8] Nettoyage
  OK  Fichiers temporaires supprimés, dépôt et journal réservés à root.

[8/8] Vérification
  OK  62 contrôles passés.

================ BILAN ================
OK  système
OK  paquets
OK  comptes
OK  gameshell
OK  ctf
OK  mémo
OK  site web
OK  incidents
Ansible : localhost                  : ok=57   changed=0    unreachable=0    failed=0    skipped=8    rescued=0    ignored=0   
Commit : ce85f6a    Durée : 0 min 27 s

BILAN : OK. La machine est prête. Ferme ta session : le stagiaire choisit son prénom sur l'écran de connexion.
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
  OK  Horloge système : 2026-11-30 00:52:28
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
  OK  Espace disque libre : 12464 Mo
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-30 01:07:22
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
  OK  Dépôt en place dans /opt/decouverte (commit ce85f6a).

[6/8] Configuration de la machine (quelques minutes)
  OK  Configuration appliquée (changed=45).

[7/8] Nettoyage
  OK  Fichiers temporaires supprimés, dépôt et journal réservés à root.

[8/8] Vérification
  OK  62 contrôles passés.

================ BILAN ================
OK  système
OK  paquets
OK  comptes
OK  gameshell
OK  ctf
OK  mémo
OK  site web
OK  incidents
Ansible : localhost                  : ok=59   changed=45   unreachable=0    failed=0    skipped=6    rescued=0    ignored=0   
Commit : ce85f6a    Durée : 0 min 54 s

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
  KO  Horloge décalée de -4361 h par rapport au miroir apt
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
  OK  Espace disque libre : 12481 Mo
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-30 00:52:28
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
  OK  Espace disque libre : 12481 Mo
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-30 00:52:59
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
  OK  Espace disque libre : 12436 Mo
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-30 01:06:09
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
  OK  Dépôt en place dans /opt/decouverte (commit ce85f6a).

[6/8] Configuration de la machine (quelques minutes)
  OK  Configuration appliquée (changed=0).

[7/8] Nettoyage
  OK  Fichiers temporaires supprimés, dépôt et journal réservés à root.

[8/8] Vérification
  OK  62 contrôles passés.

================ BILAN ================
OK  système
OK  paquets
OK  comptes
OK  gameshell
OK  ctf
OK  mémo
OK  site web
OK  incidents
Ansible : localhost                  : ok=57   changed=0    unreachable=0    failed=0    skipped=8    rescued=0    ignored=0   
Commit : ce85f6a    Durée : 0 min 52 s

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
  OK  Horloge système : 2026-11-30 01:03:56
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
  OK  Dépôt en place dans /opt/decouverte (commit ce85f6a).

[6/8] Configuration de la machine (quelques minutes)
  OK  Configuration appliquée (changed=45).

[7/8] Nettoyage
  OK  Fichiers temporaires supprimés, dépôt et journal réservés à root.

[8/8] Vérification
  OK  62 contrôles passés.

================ BILAN ================
OK  système
OK  paquets
OK  comptes
OK  gameshell
OK  ctf
OK  mémo
OK  site web
OK  incidents
Ansible : localhost                  : ok=59   changed=45   unreachable=0    failed=0    skipped=6    rescued=0    ignored=0   
Commit : ce85f6a    Durée : 2 min 11 s

BILAN : OK. La machine est prête. Ferme ta session : le stagiaire choisit son prénom sur l'écran de connexion.
```

### TA-clavier-bootstrap

```text
Journée découverte Linux : préparation de la machine
Journal complet : /var/log/decouverte-bootstrap.log

[1/8] Contrôles préalables
  OK  Système : ubuntu 26.04 amd64
  OK  Espace disque libre : 12435 Mo
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-30 00:59:56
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
  OK  Dépôt en place dans /opt/decouverte (commit ce85f6a).

[6/8] Configuration de la machine (quelques minutes)
  OK  Configuration appliquée (changed=0).

[7/8] Nettoyage
  OK  Fichiers temporaires supprimés, dépôt et journal réservés à root.

[8/8] Vérification
  OK  62 contrôles passés.

================ BILAN ================
OK  système
OK  paquets
OK  comptes
OK  gameshell
OK  ctf
OK  mémo
OK  site web
OK  incidents
!!  Clavier : disposition 'us' au lieu de 'fr' (AZERTY)
    -> Le bootstrap continue. À la fin, corrige avec : sudo decouverte-admin clavier   (te fera aussi choisir de nouveau ton mot de passe)
Ansible : localhost                  : ok=57   changed=0    unreachable=0    failed=0    skipped=8    rescued=0    ignored=0   
Commit : ce85f6a    Durée : 0 min 28 s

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
  OK  Espace disque libre : 12435 Mo
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-30 00:58:22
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
  OK  Dépôt en place dans /opt/decouverte (commit ce85f6a).

[6/8] Configuration de la machine (quelques minutes)
  OK  Configuration appliquée (changed=1).

[7/8] Nettoyage
  OK  Fichiers temporaires supprimés, dépôt et journal réservés à root.

[8/8] Vérification
  OK  62 contrôles passés.

================ BILAN ================
OK  système
OK  paquets
OK  comptes
OK  gameshell
OK  ctf
OK  mémo
OK  site web
OK  incidents
!!  paquets optionnels non installés : decouverte-paquet-inexistant 
Ansible : localhost                  : ok=57   changed=1    unreachable=0    failed=0    skipped=8    rescued=1    ignored=0   
Commit : ce85f6a    Durée : 0 min 33 s

BILAN : OK. La machine est prête. Ferme ta session : le stagiaire choisit son prénom sur l'écran de connexion.
```

### TA-prenom-compose

```text
Journée découverte Linux : préparation de la machine
Journal complet : /var/log/decouverte-bootstrap.log

[1/8] Contrôles préalables
  OK  Système : ubuntu 26.04 amd64
  OK  Espace disque libre : 12435 Mo
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-30 00:58:56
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
  OK  Dépôt en place dans /opt/decouverte (commit ce85f6a).

[6/8] Configuration de la machine (quelques minutes)
  OK  Configuration appliquée (changed=6).

[7/8] Nettoyage
  OK  Fichiers temporaires supprimés, dépôt et journal réservés à root.

[8/8] Vérification
  OK  62 contrôles passés.

================ BILAN ================
OK  système
OK  paquets
OK  comptes
OK  gameshell
OK  ctf
OK  mémo
OK  site web
OK  incidents
Ansible : localhost                  : ok=57   changed=6    unreachable=0    failed=0    skipped=8    rescued=0    ignored=0   
Commit : ce85f6a    Durée : 0 min 29 s

BILAN : OK. La machine est prête. Ferme ta session : le stagiaire choisit son prénom sur l'écran de connexion.
```

### TA-prenom-retour

```text
Journée découverte Linux : préparation de la machine
Journal complet : /var/log/decouverte-bootstrap.log

[1/8] Contrôles préalables
  OK  Système : ubuntu 26.04 amd64
  OK  Espace disque libre : 12435 Mo
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-30 00:59:26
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
  OK  Dépôt en place dans /opt/decouverte (commit ce85f6a).

[6/8] Configuration de la machine (quelques minutes)
  OK  Configuration appliquée (changed=6).

[7/8] Nettoyage
  OK  Fichiers temporaires supprimés, dépôt et journal réservés à root.

[8/8] Vérification
  OK  62 contrôles passés.

================ BILAN ================
OK  système
OK  paquets
OK  comptes
OK  gameshell
OK  ctf
OK  mémo
OK  site web
OK  incidents
Ansible : localhost                  : ok=57   changed=6    unreachable=0    failed=0    skipped=8    rescued=0    ignored=0   
Commit : ce85f6a    Durée : 0 min 28 s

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

titre de la page de départ du site avant ce bootstrap : <h1>Alex vous souhaite la bienvenue !</h1>
titre de la page de départ du site après ce bootstrap : <h1>Zoé-Lou d'Arc vous souhaite la bienvenue !</h1>
page modifiée par le stagiaire, avant le retour au prénom de test : 0dc48c7c7ba6b0284cfb53827c39b4bcf1c8640201956b6d4f7cf8ab9892f46e  /srv/site/index.html
la même page, après le bootstrap du retour au prénom de test : 0dc48c7c7ba6b0284cfb53827c39b4bcf1c8640201956b6d4f7cf8ab9892f46e  /srv/site/index.html
configuration de nginx abîmée par le test, avant ce bootstrap : configuration différente du dépôt,site non activé
configuration de nginx après ce bootstrap : configuration identique au dépôt,site activé,nginx -t sans erreur
titre de la page de départ reposée pour la suite du cycle : <h1>Alex vous souhaite la bienvenue !</h1>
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
  OK  Espace disque libre : 12476 Mo
  OK  Mémoire : 3910 Mo
  OK  Horloge système : 2026-11-30 01:08:28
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
  OK  Dépôt en place dans /opt/decouverte (commit e58eaba).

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
Commit : e58eaba    Durée : 0 min 45 s

BILAN : OK. La machine est prête. Ferme ta session : le stagiaire choisit son prénom sur l'écran de connexion.
```
